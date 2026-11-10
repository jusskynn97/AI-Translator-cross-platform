import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:ai_language_translator/network/utility/constant/network_error_message_constant.dart';
import 'package:ai_language_translator/network/utility/extension/http_response_extension.dart';
import 'package:ai_language_translator/network/utility/helper/network_response.dart';

/// A Dio interceptor to handle network errors and retries.
///
/// If error is 401, it does not retry.
class ErrorInterceptor extends Interceptor {
  ErrorInterceptor({
    required Dio dio,
    required SharedPreferences preferences,
    required this.onSessionExpired,
  }) : _dio = dio,
       _preferences = preferences;

  final SharedPreferences _preferences;
  final Dio _dio;
  final Future<void> Function() onSessionExpired;

  /// Dio instance for refresh token requests
  late final Dio _refreshDio =
      Dio(
          BaseOptions(
            baseUrl: _dio.options.baseUrl,
            connectTimeout: const Duration(
              milliseconds: NetworkConstant.connectTimeout,
            ),
            receiveTimeout: const Duration(
              milliseconds: NetworkConstant.refreshTokenReceiveTimeout,
            ),
          ),
        )
        ..interceptors.add(
          LogInterceptor(
            error: true,
            requestHeader: false,
            requestBody: true,
            responseBody: true,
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
    if (err.response?.statusCode == HttpStatus.unauthorized) {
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

    // Parse backend error envelope if available.
    if (!err.shouldSkipEnvelope) {
      final parsedError = _parseErrorEnvelope(err);

      if (parsedError != null) {
        return handler.next(parsedError);
      }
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
    final body = err.response?.data;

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
    // Prevent infinite loop
    final isRefreshRequest =
        err.requestOptions.path == ApiEndpoint.refreshToken;

    // Skip if refresh token is being requested
    if (isRefreshRequest ||
        err.requestOptions.extra[NetworkConstant.refreshed] == true) {
      if (isRefreshRequest) {
        await _clearAllTokens();
      }
      return handler.next(err);
    }

    String? newAccessToken;

    if (_isRefreshing) {
      if (_refreshTokenCompleter != null) {
        newAccessToken = await _refreshTokenCompleter!.future;
      }
    } else {
      _isRefreshing = true;
      _refreshTokenCompleter = Completer<String?>();

      try {
        // Call refresh token API
        final token = await _refreshToken();
        newAccessToken = token;
        _refreshTokenCompleter!.complete(token);
      } catch (e) {
        // Close the completer with null if refresh token fails
        _refreshTokenCompleter!.complete(null);
        newAccessToken = null;
      } finally {
        _isRefreshing = false;
        _refreshTokenCompleter = null;
      }
    }

    // If cannot refresh token, return error
    if (newAccessToken == null) {
      await _clearAllTokens();
      // Await the asynchronous callback to handle auto-login or logout cleanly
      await onSessionExpired();

      // Check if a new access token was obtained after session expired callback
      newAccessToken = _preferences.getString(NetworkConstant.accessTokenKey);

      if (newAccessToken == null) {
        return handler.next(err);
      }
    }

    // Update request options
    final requestOptions = err.requestOptions;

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

  /// Execute refresh token request
  Future<String?> _refreshToken() async {
    try {
      // Get refresh token from SharedPreferences
      final refreshToken = _preferences.getString(
        NetworkConstant.refreshTokenKey,
      );

      if (refreshToken == null) {
        return null;
      }

      // Call refresh token API
      final response = await _refreshDio.post(
        ApiEndpoint.refreshToken,
        data: {NetworkConstant.refreshKey: refreshToken},
      );

      // Parse response
      final authResponse = AuthResponseDto.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Save new access token and refresh token
      await Future.wait([
        _preferences.setString(
          NetworkConstant.accessTokenKey,
          authResponse.accessToken,
        ),
        _preferences.setString(
          NetworkConstant.refreshTokenKey,
          authResponse.refreshToken,
        ),
      ]);

      return authResponse.accessToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearAllTokens() async {
    await Future.wait([
      _preferences.remove(NetworkConstant.accessTokenKey),
      _preferences.remove(NetworkConstant.refreshTokenKey),
    ]);
  }
}
