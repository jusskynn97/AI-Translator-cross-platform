// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRequestDto _$AuthRequestDtoFromJson(Map<String, dynamic> json) =>
    AuthRequestDto(
      deviceId: json['device_id'] as String,
      platform: json['platform'] as String,
    );

Map<String, dynamic> _$AuthRequestDtoToJson(AuthRequestDto instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'platform': instance.platform,
    };
