import 'dart:io' show Platform;

import 'package:ai_language_translator/network/dto/request/auth_request_dto.dart';
import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/configuration/error_interceptor.dart';
import 'package:ai_language_translator/network/configuration/request_interceptor.dart';
import 'package:ai_language_translator/network/configuration/response_interceptor.dart';

@singleton
final class DioConfiguration {
  DioConfiguration(
    this._preferences,
    this._packageInfo,
    @Named('deviceID') this._deviceID,
  );

  final SharedPreferences _preferences;
  final PackageInfo _packageInfo;
  final String _deviceID;

  /// Dio for the main App services
  Dio getAppDio() {
    return _createDio(baseUrl: ApiEndpoint.baseUrl, isHub: false);
  }

  /// Dio for the central Hub services (Ads, Installs)
  Dio getHubDio() {
    return _createDio(baseUrl: HubEndpoint.baseUrl, isHub: true);
  }

  Dio _createDio({required String baseUrl, required bool isHub}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 10),
        contentType: Headers.jsonContentType,
      ),
    );

    dio.interceptors.addAll([
      RequestInterceptor(
        preferences: _preferences,
        type: isHub ? .hub : .app,
        packageInfo: _packageInfo,
        deviceId: _deviceID,
      ),
      ErrorInterceptor(
        dio: dio,
        preferences: _preferences,
        authenticateDevice: isHub || baseUrl.isEmpty
            ? null
            : _authenticateDevice,
      ),
      const ResponseInterceptor(),
      LogInterceptor(error: false, requestHeader: false, responseHeader: false),
    ]);

    return dio;
  }

  Future<AuthResponseDto> _authenticateDevice(Dio dio) async {
    final platform = Platform.isIOS
        ? NetworkConstant.platformIOS
        : Platform.isAndroid
        ? NetworkConstant.platformAndroid
        : Platform.operatingSystem;
    final request = AuthRequestDto(deviceId: _deviceID, platform: platform);
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoint.authToken,
      data: request.toJson(),
    );
    return AuthResponseDto.fromJson(response.data!);
  }
}
