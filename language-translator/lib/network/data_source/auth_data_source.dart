import 'package:ai_language_translator/network/configuration/retrofit_annotation.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/dto/request/auth_request_dto.dart';
import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';

part 'auth_data_source.g.dart';

@lazySingleton
@RestApi()
abstract class AuthDataSource {
  @factoryMethod
  factory AuthDataSource(@Named('appDio') Dio dio) = _AuthDataSource;

  @POST(ApiEndpoint.authToken)
  @SkipEnvelope
  Future<AuthResponseDto> authenticate({
    @Body() required AuthRequestDto request,
  });
}
