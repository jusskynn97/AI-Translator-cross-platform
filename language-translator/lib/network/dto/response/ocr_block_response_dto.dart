import 'package:json_annotation/json_annotation.dart';

part 'ocr_block_response_dto.g.dart';

@JsonSerializable(createToJson: false)
class OcrBlockResponseDto {
  const OcrBlockResponseDto({
    required this.id,
    required this.sourceText,
    required this.translatedText,
    this.bbox,
  });

  final String id;

  @JsonKey(name: 'source_text')
  final String sourceText;

  @JsonKey(name: 'translated_text')
  final String translatedText;

  final Map<String, dynamic>? bbox;

  factory OcrBlockResponseDto.fromJson(Map<String, dynamic> json) =>
      _$OcrBlockResponseDtoFromJson(json);
}
