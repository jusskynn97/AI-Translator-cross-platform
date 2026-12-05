import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class AdRepository {
  /// Get fullscreen ad frequency.
  Future<Result<int>> getFullscreenAdFrequency();

  /// Get cross-promotion advertisement.
  Future<Result<Advertisement>> getCrossPromotionAd();

  /// Send ads event.
  Future<Result<void>> sendAdsEvent({
    required String event,
    required String promotedAppId,
  });
}
