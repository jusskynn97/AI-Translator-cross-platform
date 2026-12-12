import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class TranslationRepository {
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
    bool offlineOnly = false,
  });

  Future<Result<OcrTranslationResult>> translateOcrBlocks({
    required List<OcrBlockRequestDto> blocks,
    String? sourceLanguage,
    required String targetLanguage,
  });
}
