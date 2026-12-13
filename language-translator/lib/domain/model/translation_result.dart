import 'package:json_annotation/json_annotation.dart';

part 'translation_result.g.dart';

@JsonSerializable()
class TranslationResult {
  const TranslationResult({
    required this.requestId,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.translatedText,
    required this.cached,
    this.onDevice = false,
  });

  @JsonKey(name: 'request_id')
  final String requestId;

  @JsonKey(name: 'source_language')
  final String sourceLanguage;

  @JsonKey(name: 'target_language')
  final String targetLanguage;

  @JsonKey(name: 'translated_text')
  final String translatedText;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool onDevice;

  @JsonKey(name: 'cached')
  final bool cached;

  factory TranslationResult.fromJson(Map<String, dynamic> json) =>
      _$TranslationResultFromJson(json);

  Map<String, dynamic> toJson() => _$TranslationResultToJson(this);
}
