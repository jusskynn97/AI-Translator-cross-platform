// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advertisement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Advertisement _$AdvertisementFromJson(Map<String, dynamic> json) =>
    Advertisement(
      appId: json['app_id'] as String,
      headline: json['headline'] as String,
      imageUrl: json['promotion_image'] as String,
      storeUrl: json['store_url'] as String,
    );

Map<String, dynamic> _$AdvertisementToJson(Advertisement instance) =>
    <String, dynamic>{
      'app_id': instance.appId,
      'headline': instance.headline,
      'promotion_image': instance.imageUrl,
      'store_url': instance.storeUrl,
    };
