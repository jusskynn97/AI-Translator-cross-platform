import 'package:json_annotation/json_annotation.dart';

part 'feedback_request_dto.g.dart';

@JsonSerializable()
class FeedbackRequestDto {
  const FeedbackRequestDto({required this.content, required this.email});

  @JsonKey(name: 'content')
  final String content;

  @JsonKey(name: 'email')
  final String email;

  factory FeedbackRequestDto.fromJson(Map<String, dynamic> json) =>
      _$FeedbackRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackRequestDtoToJson(this);
}
