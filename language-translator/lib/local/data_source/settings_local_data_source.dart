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
}
