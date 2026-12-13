// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_block_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OcrBlockRequestDto _$OcrBlockRequestDtoFromJson(Map<String, dynamic> json) =>
    OcrBlockRequestDto(
      id: json['id'] as String,
      text: json['text'] as String,
      bbox: json['bbox'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$OcrBlockRequestDtoToJson(OcrBlockRequestDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'bbox': instance.bbox,
    };
