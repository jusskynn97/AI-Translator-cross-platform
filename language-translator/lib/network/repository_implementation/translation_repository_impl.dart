import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/network/data_source/translation_data_source.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/network/dto/request/ocr_translation_request_dto.dart';

@LazySingleton(as: TranslationRepository)
class TranslationRepositoryImpl implements TranslationRepository {
  TranslationRepositoryImpl(this._translationDataSource);

  final TranslationDataSource _translationDataSource;

  @override
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final request = TranslationTextRequestDto(
        text: text,
        sourceLanguage: sourceLanguage ?? 'auto',
        targetLanguage: targetLanguage,
      );
      final response = await _translationDataSource.translateText(
        request: request,
      );
      return .success(response);
    } catch (e) {
      return .error(e);
    }
  }

  @override
  Future<Result<OcrTranslationResult>> translateOcrBlocks({
    required List<OcrBlockRequestDto> blocks,
    String? sourceLanguage,
    required String targetLanguage,
    String? provider,
  }) async {
    try {
      final request = OcrTranslationRequestDto(
        sourceLanguage: sourceLanguage ?? 'auto',
        targetLanguage: targetLanguage,
        blocks: blocks,
        // If provider is null it will return 'fake'
        // Use 'fake' for test, assign provider when public
        provider: provider ?? 'fake',
      );

      final Map<String, OcrBlockRequestDto> requestMap = {
        for (final b in blocks) b.id: b,
      };

      final response = await _translationDataSource.translateOcrBlocks(
        request: request,
      );

      final mergedBlocks = response.blocks.map((block) {
        if (block.rawBboxMap.isEmpty && requestMap.containsKey(block.id)) {
          final requestBlock = requestMap[block.id]!;
          return OcrTranslatedBlock.fromBboxMap(
            id: block.id,
            sourceText: block.sourceText,
            translatedText: block.translatedText,
            bboxMap: requestBlock.bbox,
          );
        }
        return block;
      }).toList();

      return .success(response.copyWith(blocks: mergedBlocks));
    } catch (e) {
      return .error(e);
    }
  }
}
