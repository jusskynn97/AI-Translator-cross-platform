// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translation_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TranslationResult _$TranslationResultFromJson(Map<String, dynamic> json) =>
    TranslationResult(
      requestId: json['request_id'] as String,
      sourceLanguage: json['source_language'] as String,
      targetLanguage: json['target_language'] as String,
      translatedText: json['translated_text'] as String,
      cached: json['cached'] as bool,
    );

Map<String, dynamic> _$TranslationResultToJson(TranslationResult instance) =>
    <String, dynamic>{
      'request_id': instance.requestId,
      'source_language': instance.sourceLanguage,
      'target_language': instance.targetLanguage,
      'translated_text': instance.translatedText,
      'cached': instance.cached,
    };
