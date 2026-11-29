// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translation_text_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TranslationTextRequestDto _$TranslationTextRequestDtoFromJson(
  Map<String, dynamic> json,
) => TranslationTextRequestDto(
  text: json['text'] as String,
  sourceLanguage: json['source_language'] as String? ?? 'auto',
  targetLanguage: json['target_language'] as String? ?? 'en',
);

Map<String, dynamic> _$TranslationTextRequestDtoToJson(
  TranslationTextRequestDto instance,
) => <String, dynamic>{
  'text': instance.text,
  'source_language': instance.sourceLanguage,
  'target_language': instance.targetLanguage,
};
