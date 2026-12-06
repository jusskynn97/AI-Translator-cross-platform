import 'package:json_annotation/json_annotation.dart';

export 'package:ai_language_translator/utility/enumeration/ad_event.dart';

part 'advertisement.g.dart';

/// The model for an advertisement.
@JsonSerializable(createToJson: false)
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
