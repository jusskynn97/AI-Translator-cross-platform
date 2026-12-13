import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/configuration/retrofit_annotation.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/network/dto/request/ocr_translation_request_dto.dart';

part 'translation_data_source.g.dart';

@lazySingleton
@RestApi()
abstract class TranslationDataSource {
  @factoryMethod
  factory TranslationDataSource(@Named('appDio') Dio dio) =
      _TranslationDataSource;

  @POST(ApiEndpoint.translationText)
  @SkipEnvelope
  Future<TranslationResult> translateText({
    @Body() required TranslationTextRequestDto request,
  });

  @POST(ApiEndpoint.translationOcr)
  @SkipEnvelope
  Future<OcrTranslationResult> translateOcrBlocks({
    @Body() required OcrTranslationRequestDto request,
    @DioOptions() required Options options,
  });

  @MultiPart()
  @POST(ApiEndpoint.translationDocument)
  @SkipEnvelope
  Future<HttpResponse<List<int>>> translateDocument({
    @Part(name: 'file') required MultipartFile file,
    @Part(name: 'source_language') required String sourceLanguage,
    @Part(name: 'target_language') required String targetLanguage,
    @DioOptions() required Options options,
  });
}
