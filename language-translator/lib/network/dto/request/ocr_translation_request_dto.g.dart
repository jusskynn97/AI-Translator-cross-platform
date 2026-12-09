// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_translation_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OcrTranslationRequestDto _$OcrTranslationRequestDtoFromJson(
  Map<String, dynamic> json,
) => OcrTranslationRequestDto(
  sourceLanguage: json['source_language'] as String,
  targetLanguage: json['target_language'] as String,
  blocks: (json['blocks'] as List<dynamic>)
      .map((e) => OcrBlockRequestDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  provider: json['provider'] as String,
);

Map<String, dynamic> _$OcrTranslationRequestDtoToJson(
  OcrTranslationRequestDto instance,
) => <String, dynamic>{
  'source_language': instance.sourceLanguage,
  'target_language': instance.targetLanguage,
  'blocks': instance.blocks,
  'provider': instance.provider,
};
