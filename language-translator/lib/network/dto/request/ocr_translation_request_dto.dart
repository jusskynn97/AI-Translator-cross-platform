import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ocr_translation_request_dto.g.dart';

@JsonSerializable()
class OcrTranslationRequestDto {
  const OcrTranslationRequestDto({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.blocks,
    required this.provider,
  });

  @JsonKey(name: 'source_language')
  final String sourceLanguage;

  @JsonKey(name: 'target_language')
  final String targetLanguage;

  final List<OcrBlockRequestDto> blocks;
  final String provider;

  factory OcrTranslationRequestDto.fromJson(Map<String, dynamic> json) =>
      _$OcrTranslationRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$OcrTranslationRequestDtoToJson(this);
}
