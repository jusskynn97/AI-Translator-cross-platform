import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/dto/request/feedback_request_dto.dart';

part 'feedback_data_source.g.dart';

@lazySingleton
@RestApi()
abstract class FeedbackDataSource {
  @factoryMethod
  factory FeedbackDataSource(@Named('appDio') Dio dio) = _FeedbackDataSource;

  @POST(ApiEndpoint.feedback)
  Future<void> sendFeedback({
    @Body() required FeedbackRequestDto request,
    @Header('Idempotency-Key') required String submissionKey,
  });
}
