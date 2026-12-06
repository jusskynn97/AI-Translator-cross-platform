import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract interface class AdRepository {
  /// Fetch a cross-promotion advertisement.
  Future<Result<Advertisement>> getCrossPromotionAd();

  /// Send an advertisement interaction event (click, skip).
  Future<Result<void>> sendAdEvent({
    required String targetAppId,
    required AdEvent event,
  });
}
