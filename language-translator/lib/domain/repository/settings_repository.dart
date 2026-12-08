import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class SettingsRepository {
  /// Check whether onboarding has been completed
  Future<Result<bool>> getIsOnboardingCompleted();

  /// Set whether onboarding has been completed
  Future<Result<void>> setOnboardingCompleted({bool completed = true});

  /// Get preferred online voice ID for a given language
  Future<Result<String?>> getOnlineVoiceId(TranslationLanguage language);

  /// Save preferred online voice ID for a given language
  Future<Result<void>> saveOnlineVoiceId(
    TranslationLanguage language,
    String voiceId,
  );

  /// Get preferred offline voice ID for a given language
  Future<Result<String?>> getOfflineVoiceId(TranslationLanguage language);

  /// Save preferred offline voice ID for a given language
  Future<Result<void>> saveOfflineVoiceId(
    TranslationLanguage language,
    String voiceId,
  );

  /// Get playback speed setting
  Future<Result<double>> getPlaybackSpeed();

  /// Save playback speed setting
  Future<Result<void>> savePlaybackSpeed(double speed);

  /// Get the last-saved source language. `null` means Auto-Detect (or
  /// nothing saved yet).
  Future<Result<TranslationLanguage?>> getSourceLanguage();

  /// Save the source language. Pass `null` to persist Auto-Detect.
  Future<Result<void>> saveSourceLanguage(TranslationLanguage? language);

  /// Get the last-saved target language, if any.
  Future<Result<TranslationLanguage?>> getTargetLanguage();

  /// Save the target language.
  Future<Result<void>> saveTargetLanguage(TranslationLanguage language);

  /// Whether the user currently has an active premium subscription.
  bool get isPro;

  /// Update and persist the user's premium status.
  Future<void> setProStatus(bool isPro);

  /// Get the ID of the currently purchased subscription package, if any.
  String? get purchasedPackage;

  /// Get the transaction date and time of the current purchase.
  DateTime? get purchaseTime;

  /// Get the expiration date and time of the active subscription.
  DateTime? get expiryTime;

  /// Save and persist purchase details locally after a successful transaction or restore.
  Future<void> savePurchaseDetails({
    required String packageId,
    required DateTime purchaseTime,
    required DateTime expiryTime,
  });
}
