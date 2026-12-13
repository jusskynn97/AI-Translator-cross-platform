import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:ai_language_translator/network/utility/constant/network_error_message_constant.dart';
import 'package:ai_language_translator/network/utility/helper/network_response.dart';

/// A Dio interceptor to handle network errors and retries.
///
class ErrorInterceptor extends Interceptor {
  ErrorInterceptor({
    required Dio dio,
    required SharedPreferences preferences,
    this.authenticateDevice,
  }) : _dio = dio,
       _preferences = preferences;

  final SharedPreferences _preferences;
  final Dio _dio;
  final Future<AuthResponseDto> Function(Dio)? authenticateDevice;

  /// Separate client so session failures cannot re-enter this interceptor.
  late final Dio _sessionDio = Dio(
    BaseOptions(
      baseUrl: _dio.options.baseUrl,
      contentType: Headers.jsonContentType,
      connectTimeout: const Duration(
        milliseconds: NetworkConstant.connectTimeout,
      ),
      receiveTimeout: const Duration(
        milliseconds: NetworkConstant.refreshTokenReceiveTimeout,
      ),
    ),
  );

  bool _isRefreshing = false;
  Completer<String?>? _refreshTokenCompleter;
  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Normalize no internet / socket failures.
    if (_isConnectionError(err)) {
      return handler.next(
        DioException(
          requestOptions: err.requestOptions,
          type: DioExceptionType.connectionError,
          error: err.error,
          stackTrace: err.stackTrace,
          message: NetworkErrorMessageConstant.noInternetConnection,
        ),
      );
    }

    /// Handle unauthorized -> refresh token
    if (authenticateDevice != null &&
        err.response?.statusCode == HttpStatus.unauthorized) {
      await _handleRefreshToken(err, handler);
      return;
    }

    /// Handle internal server error
    if (err.response?.statusCode == HttpStatus.forbidden ||
        err.response?.statusCode == HttpStatus.internalServerError) {
      return handler.next(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: err.error,
          stackTrace: err.stackTrace,
          message: NetworkErrorMessageConstant.commonError,
        ),
      );
    }

    // Retry transient failures.
    if (_shouldRetry(err)) {
      final response = await _retry(err);

      if (response != null) {
        return handler.resolve(response);
      }
    }

    // Normalize timeout errors after retries are exhausted.
    if (_isTimeoutError(err)) {
      return handler.next(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: err.error,
          stackTrace: err.stackTrace,
          message: NetworkErrorMessageConstant.timeoutError,
        ),
      );
    }

    final parsedError = _parseErrorEnvelope(err);
    if (parsedError != null) {
      return handler.next(parsedError);
    }

    // Fallback to original error.
    return handler.next(err);
  }

  /// Whether the error is retryable.
  bool _shouldRetry(DioException err) {
    return _isTimeoutError(err);
  }

  /// Whether the error is caused by connectivity issues.
  bool _isConnectionError(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.error is SocketException;
  }

  /// Whether the error is timeout related.
  bool _isTimeoutError(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout;
  }

  /// Attempts to retry the failed request.
  Future<Response<dynamic>?> _retry(DioException err) async {
    final options = err.requestOptions;

    final retryCount = (options.extra[NetworkConstant.retryCount] ?? 0) as int;

    if (retryCount >= NetworkConstant.maxRetryCount) {
      return null;
    }

    try {
      options.extra[NetworkConstant.retryCount] = retryCount + 1;

      await Future<void>.delayed(
        const Duration(milliseconds: NetworkConstant.retryDelay),
      );

      if (options.data is FormData) {
        options.data = (options.data as FormData).clone();
      }

      return await _dio.fetch(options);
    } on DioException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Attempts to parse backend error envelope.
  DioException? _parseErrorEnvelope(DioException err) {
    var body = err.response?.data;
    if (body is List<int>) {
      try {
        body = jsonDecode(utf8.decode(body));
        err.response?.data = body;
      } on FormatException {
        return null;
      }
    }

    if (body is! Map<String, dynamic>) {
      return null;
    }

    final parsedBody = NetworkResponse.fromJson(body);

    if (parsedBody?.error == null) {
      return null;
    }

    return DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: parsedBody?.error?.fields ?? err.error,
      stackTrace: err.stackTrace,
      message: parsedBody?.error?.message ?? err.message,
    );
  }

  /// Handle unauthorized -> refresh token
  Future<void> _handleRefreshToken(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    if (requestOptions.path == ApiEndpoint.authToken ||
        requestOptions.path == ApiEndpoint.refreshToken ||
        requestOptions.extra[NetworkConstant.refreshed] == true) {
      return handler.next(err);
    }

    final savedToken = _preferences.getString(NetworkConstant.accessTokenKey);
    final rejectedHeader =
        requestOptions.headers[NetworkConstant.authorizationHeader];
    String? newAccessToken;
    if (savedToken != null && rejectedHeader != 'Bearer $savedToken') {
      // Another request renewed the session while this request was in flight.
      newAccessToken = savedToken;
    } else if (_isRefreshing) {
      newAccessToken = await _refreshTokenCompleter!.future;
    } else {
      _isRefreshing = true;
      final completer = _refreshTokenCompleter = Completer<String?>();
      try {
        newAccessToken = await _renewSession();
      } catch (_) {
        newAccessToken = null;
      } finally {
        completer.complete(newAccessToken);
        _isRefreshing = false;
        _refreshTokenCompleter = null;
      }
    }

    if (newAccessToken == null) {
      return handler.next(err);
    }

    requestOptions.extra[NetworkConstant.refreshed] = true;
    requestOptions.headers[NetworkConstant.authorizationHeader] =
        'Bearer $newAccessToken';

    if (requestOptions.data is FormData) {
      requestOptions.data = (requestOptions.data as FormData).clone();
    }

    try {
      // Retry the request with new access token
      final retryResponse = await _dio.fetch(requestOptions);

      // Notify Dio that the request was successful, return data to repository
      return handler.resolve(retryResponse);
    } catch (retryError) {
      // If retry failed, return error
      if (retryError is DioException) {
        return handler.next(retryError);
      }
      return handler.next(err);
    }
  }

  Future<String> _renewSession() async {
    final refreshToken = _preferences.getString(
      NetworkConstant.refreshTokenKey,
    );
    AuthResponseDto? session;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        final response = await _sessionDio.post<Map<String, dynamic>>(
          ApiEndpoint.refreshToken,
          data: {NetworkConstant.refreshKey: refreshToken},
        );
        session = AuthResponseDto.fromJson(response.data!);
      } on DioException catch (error) {
        if (error.response?.statusCode != HttpStatus.unauthorized) rethrow;
      }
    }

    session ??= await authenticateDevice!(_sessionDio);
    final saved = await Future.wait([
      _preferences.setString(
        NetworkConstant.accessTokenKey,
        session.accessToken,
      ),
      _preferences.setString(
        NetworkConstant.refreshTokenKey,
        session.refreshToken,
      ),
    ]);
    if (saved.contains(false)) {
      throw StateError('Unable to save the device session.');
    }
    return session.accessToken;
  }
}
