// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_block_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OcrBlockResponseDto _$OcrBlockResponseDtoFromJson(Map<String, dynamic> json) =>
    OcrBlockResponseDto(
      id: json['id'] as String,
      sourceText: json['source_text'] as String,
      translatedText: json['translated_text'] as String,
      bbox: json['bbox'] as Map<String, dynamic>?,
    );
