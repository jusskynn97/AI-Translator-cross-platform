import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';

class OcrTranslationRequestDto {
  const OcrTranslationRequestDto({
    required this.blocks,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final List<OcrBlockRequestDto> blocks;
  final String sourceLanguage;
  final String targetLanguage;

  Map<String, dynamic> toJson() => {
    'blocks': blocks.map((block) => block.toJson()).toList(),
    'source_language': sourceLanguage,
    'target_language': targetLanguage,
  };
}
