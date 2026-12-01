import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class SettingsRepository {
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
}
