// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedbackRequestDto _$FeedbackRequestDtoFromJson(Map<String, dynamic> json) =>
    FeedbackRequestDto(
      content: json['content'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$FeedbackRequestDtoToJson(FeedbackRequestDto instance) =>
    <String, dynamic>{'content': instance.content, 'email': instance.email};
