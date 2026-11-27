import 'package:json_annotation/json_annotation.dart';

part 'auth_request_dto.g.dart';

@JsonSerializable()
class AuthRequestDto {
  const AuthRequestDto({required this.deviceId, required this.platform});

  @JsonKey(name: 'device_id')
  final String deviceId;

  @JsonKey(name: 'platform')
  final String platform;

  factory AuthRequestDto.fromJson(Map<String, dynamic> json) =>
      _$AuthRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AuthRequestDtoToJson(this);
}
