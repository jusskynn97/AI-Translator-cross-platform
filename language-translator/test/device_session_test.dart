import 'dart:convert';
import 'dart:io';

import 'package:ai_language_translator/network/configuration/error_interceptor.dart';
import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'first API call obtains a session and an expired token is renewed',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      var issued = 0;
      var refreshed = 0;
      var acceptedAccessToken = 'access-1';
      server.listen((request) async {
        request.response.headers.contentType = ContentType.json;
        final payload = jsonDecode(await utf8.decoder.bind(request).join());
        switch (request.uri.path) {
          case '/api/v1/auth/token/':
            expect(payload, {'device_id': 'test-phone', 'platform': 'ANDROID'});
            issued++;
            request.response.write(
              jsonEncode({
                'access_token': 'access-1',
                'refresh_token': 'refresh-1',
              }),
            );
          case '/api/v1/auth/refresh/':
            expect(payload, {'refresh': 'refresh-1'});
            refreshed++;
            request.response.write(
              jsonEncode({
                'access_token': 'access-2',
                'refresh_token': 'refresh-2',
              }),
            );
          default:
            final token = request.headers.value(
              HttpHeaders.authorizationHeader,
            );
            if (token == 'Bearer $acceptedAccessToken') {
              request.response.write('{"translated_text":"Chào bạn"}');
            } else {
              request.response.statusCode = HttpStatus.unauthorized;
              request.response.write('{}');
            }
        }
        await request.response.close();
      });

      final dio = Dio(
        BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}/api/v1'),
      );
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final token = preferences.getString(NetworkConstant.accessTokenKey);
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
      dio.interceptors.add(
        ErrorInterceptor(
          dio: dio,
          preferences: preferences,
          authenticateDevice: (client) async {
            final response = await client.post<Map<String, dynamic>>(
              '/auth/token/',
              data: {'device_id': 'test-phone', 'platform': 'ANDROID'},
            );
            return AuthResponseDto.fromJson(response.data!);
          },
        ),
      );

      Future<Response<dynamic>> translate() =>
          dio.post('/translations/text/', data: {'text': 'Hello'});
      expect((await translate()).data, {'translated_text': 'Chào bạn'});
      expect(issued, 1);
      acceptedAccessToken = 'access-2';
      expect((await translate()).data, {'translated_text': 'Chào bạn'});
      expect(issued, 1);
      expect(refreshed, 1);
    },
  );
}
