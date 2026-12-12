import 'package:ai_language_translator/local/utility/constant/share_preference_key.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owns all raw read/write access to local storage (SharedPreferences) for
/// app settings. This is the only place allowed to talk to
/// [SharedPreferences] directly for these keys.
///
/// [SettingsRepositoryImpl] calls into this data source instead of touching
/// SharedPreferences itself, and view models never use this class directly -
/// they only go through the repository.
@lazySingleton
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._preferences);

  final SharedPreferences _preferences;

  /// Check whether onboarding has been completed.
  bool get isOnboardingCompleted =>
      _preferences.getBool(SharedPreferenceKey.onboardingCompleted) ?? false;

  /// Set onboarding completed status in local storage.
  Future<void> setOnboardingCompleted({bool completed = true}) async {
    final saved = await _preferences.setBool(
      SharedPreferenceKey.onboardingCompleted,
      completed,
    );
    if (!saved) throw StateError('Could not persist onboarding status.');
  }

  String? getOnlineVoiceId(String languageCode) => _preferences.getString(
    '${SharedPreferenceKey.onlineVoicePrefix}$languageCode',
  );

  Future<void> saveOnlineVoiceId(String languageCode, String voiceId) =>
      _preferences.setString(
        '${SharedPreferenceKey.onlineVoicePrefix}$languageCode',
        voiceId,
      );

  String? getOfflineVoiceId(String languageCode) => _preferences.getString(
    '${SharedPreferenceKey.offlineVoicePrefix}$languageCode',
  );

  Future<void> saveOfflineVoiceId(String languageCode, String voiceId) =>
      _preferences.setString(
        '${SharedPreferenceKey.offlineVoicePrefix}$languageCode',
        voiceId,
      );

  double? getPlaybackSpeed() =>
      _preferences.getDouble(SharedPreferenceKey.playbackSpeed);

  Future<void> savePlaybackSpeed(double speed) =>
      _preferences.setDouble(SharedPreferenceKey.playbackSpeed, speed);

  /// Last-selected source language code. `null` means Auto-Detect (or
  /// nothing saved yet).
  String? getSourceLanguageCode() =>
      _preferences.getString(SharedPreferenceKey.sourceLanguageCode);

  /// Persist the source language code. Pass `null` to store Auto-Detect.
  Future<void> saveSourceLanguageCode(String? code) {
    if (code == null) {
      return _preferences.remove(SharedPreferenceKey.sourceLanguageCode);
    }
    return _preferences.setString(SharedPreferenceKey.sourceLanguageCode, code);
  }

  /// Last-selected target language code, if any was ever saved.
  String? getTargetLanguageCode() =>
      _preferences.getString(SharedPreferenceKey.targetLanguageCode);

  Future<void> saveTargetLanguageCode(String code) =>
      _preferences.setString(SharedPreferenceKey.targetLanguageCode, code);

  /// Whether the user currently has active pro status.
  bool getIsPro() => _preferences.getBool(SharedPreferenceKey.isPro) ?? false;

  /// Save or update user pro status.
  Future<void> saveProStatus(bool isPro) async {
    if (!await _preferences.setBool(SharedPreferenceKey.isPro, isPro)) {
      throw StateError('Could not save Premium setting.');
    }
    if (!isPro) {
      await clearPurchaseDetails();
    }
  }

  /// Get the currently stored package ID.
  String? getPurchasedPackage() =>
      _preferences.getString(SharedPreferenceKey.purchasedPackage);

  /// Get the original purchase timestamp.
  DateTime? getPurchaseTime() {
    final timeStr = _preferences.getString(SharedPreferenceKey.purchaseTime);
    if (timeStr == null) return null;
    return DateTime.tryParse(timeStr);
  }

  /// Get the package expiration timestamp.
  DateTime? getExpiryTime() {
    final timeStr = _preferences.getString(SharedPreferenceKey.expiryTime);
    if (timeStr == null) return null;
    return DateTime.tryParse(timeStr);
  }

  /// Persist purchase information to local storage.
  Future<void> savePurchaseDetails({
    required String packageId,
    required DateTime purchaseTime,
    required DateTime expiryTime,
  }) async {
    await Future.wait([
      _preferences.setString(SharedPreferenceKey.purchasedPackage, packageId),
      _preferences.setString(
        SharedPreferenceKey.purchaseTime,
        purchaseTime.toIso8601String(),
      ),
      _preferences.setString(
        SharedPreferenceKey.expiryTime,
        expiryTime.toIso8601String(),
      ),
      _preferences.setBool(SharedPreferenceKey.isPro, true),
    ]);
  }

  /// Clear all stored purchase information when premium status is revoked.
  Future<void> clearPurchaseDetails() async {
    await Future.wait([
      _preferences.remove(SharedPreferenceKey.purchasedPackage),
      _preferences.remove(SharedPreferenceKey.purchaseTime),
      _preferences.remove(SharedPreferenceKey.expiryTime),
    ]);
  }
}
