import 'package:json_annotation/json_annotation.dart';

part 'advertisement.g.dart';

/// The model for an advertisement, including the headline, promotion image URL,
/// and download URL.
@JsonSerializable()
class Advertisement {
  const Advertisement({
    required this.appId,
    required this.headline,
    required this.imageUrl,
    required this.storeUrl,
  });

  @JsonKey(name: 'app_id')
  final String appId;

  @JsonKey(name: 'headline')
  final String headline;
  @JsonKey(name: 'promotion_image')
  final String imageUrl;
  @JsonKey(name: 'store_url')
  final String storeUrl;

  factory Advertisement.fromJson(Map<String, dynamic> json) =>
      _$AdvertisementFromJson(json);

  @override
  String toString() =>
      'Advertisement{appId: $appId, headline: $headline, imageUrl: $imageUrl, storeUrl: $storeUrl}';
}
