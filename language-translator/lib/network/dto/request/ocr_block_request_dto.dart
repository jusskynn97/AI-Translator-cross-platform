import 'package:json_annotation/json_annotation.dart';

part 'ocr_block_request_dto.g.dart';

@JsonSerializable()
class OcrBlockRequestDto {
  const OcrBlockRequestDto({
    required this.id,
    required this.text,
    required this.bbox,
  });

  final String id;
  final String text;
  final Map<String, dynamic> bbox;

  factory OcrBlockRequestDto.fromJson(Map<String, dynamic> json) =>
      _$OcrBlockRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$OcrBlockRequestDtoToJson(this);
}
