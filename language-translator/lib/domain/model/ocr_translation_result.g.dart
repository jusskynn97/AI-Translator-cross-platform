// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_translation_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OcrTranslationResult _$OcrTranslationResultFromJson(
  Map<String, dynamic> json,
) => OcrTranslationResult(
  requestId: json['request_id'] as String?,
  sourceLanguage: json['source_language'] as String?,
  targetLanguage: json['target_language'] as String?,
  provider: json['provider'] as String?,
  blocks: (json['blocks'] as List<dynamic>)
      .map((e) => OcrTranslatedBlock.fromJson(e as Map<String, dynamic>))
      .toList(),
);
