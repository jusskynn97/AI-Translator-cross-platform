import 'package:json_annotation/json_annotation.dart';

part 'translation_text_request_dto.g.dart';

@JsonSerializable()
class TranslationTextRequestDto {
  const TranslationTextRequestDto({
    required this.text,
    this.sourceLanguage = 'auto',
    this.targetLanguage = 'en',
  });

  @JsonKey(name: 'text')
  final String text;

  @JsonKey(name: 'source_language')
  final String sourceLanguage;

  @JsonKey(name: 'target_language')
  final String targetLanguage;

  factory TranslationTextRequestDto.fromJson(Map<String, dynamic> json) =>
      _$TranslationTextRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TranslationTextRequestDtoToJson(this);
}
