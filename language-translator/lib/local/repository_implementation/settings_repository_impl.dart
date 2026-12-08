import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/local/data_source/settings_local_data_source.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<Result<bool>> getIsOnboardingCompleted() async {
    try {
      final isCompleted = _localDataSource.isOnboardingCompleted;
      return .success(isCompleted);
    } catch (e) {
      return .error(Exception('Failed to get onboarding completed status: $e'));
    }
  }

  @override
  Future<Result<void>> setOnboardingCompleted({bool completed = true}) async {
    try {
      await _localDataSource.setOnboardingCompleted(completed: completed);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to set onboarding completed status: $e'));
    }
  }

  @override
  Future<Result<String?>> getOnlineVoiceId(TranslationLanguage language) async {
    try {
      final voiceId = _localDataSource.getOnlineVoiceId(language.code);
      return .success(voiceId);
    } catch (e) {
      return .error(Exception('Failed to get online voice id: $e'));
    }
  }

  @override
  Future<Result<void>> saveOnlineVoiceId(
    TranslationLanguage language,
    String voiceId,
  ) async {
    try {
      await _localDataSource.saveOnlineVoiceId(language.code, voiceId);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save online voice id: $e'));
    }
  }

  @override
  Future<Result<String?>> getOfflineVoiceId(
    TranslationLanguage language,
  ) async {
    try {
      final voiceId = _localDataSource.getOfflineVoiceId(language.code);
      return .success(voiceId);
    } catch (e) {
      return .error(Exception('Failed to get offline voice id: $e'));
    }
  }

  @override
  Future<Result<void>> saveOfflineVoiceId(
    TranslationLanguage language,
    String voiceId,
  ) async {
    try {
      await _localDataSource.saveOfflineVoiceId(language.code, voiceId);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save offline voice id: $e'));
    }
  }

  @override
  Future<Result<double>> getPlaybackSpeed() async {
    try {
      final speed = _localDataSource.getPlaybackSpeed() ?? 1.0;
      return .success(speed);
    } catch (e) {
      return .error(Exception('Failed to get playback speed: $e'));
    }
  }

  @override
  Future<Result<void>> savePlaybackSpeed(double speed) async {
    try {
      await _localDataSource.savePlaybackSpeed(speed);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save playback speed: $e'));
    }
  }

  @override
  Future<Result<TranslationLanguage?>> getSourceLanguage() async {
    try {
      final code = _localDataSource.getSourceLanguageCode();
      return .success(code == null ? null : TranslationLanguage.fromCode(code));
    } catch (e) {
      return .error(Exception('Failed to get source language: $e'));
    }
  }

  @override
  Future<Result<void>> saveSourceLanguage(TranslationLanguage? language) async {
    try {
      await _localDataSource.saveSourceLanguageCode(language?.code);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save source language: $e'));
    }
  }

  @override
  Future<Result<TranslationLanguage?>> getTargetLanguage() async {
    try {
      final code = _localDataSource.getTargetLanguageCode();
      return .success(code == null ? null : TranslationLanguage.fromCode(code));
    } catch (e) {
      return .error(Exception('Failed to get target language: $e'));
    }
  }

  @override
  Future<Result<void>> saveTargetLanguage(TranslationLanguage language) async {
    try {
      await _localDataSource.saveTargetLanguageCode(language.code);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save target language: $e'));
    }
  }

  @override
  bool get isPro => _localDataSource.getIsPro();

  @override
  Future<void> setProStatus(bool isPro) async {
    await _localDataSource.saveProStatus(isPro);
  }

  @override
  String? get purchasedPackage => _localDataSource.getPurchasedPackage();

  @override
  DateTime? get purchaseTime => _localDataSource.getPurchaseTime();

  @override
  DateTime? get expiryTime => _localDataSource.getExpiryTime();

  @override
  Future<void> savePurchaseDetails({
    required String packageId,
    required DateTime purchaseTime,
    required DateTime expiryTime,
  }) async {
    await _localDataSource.savePurchaseDetails(
      packageId: packageId,
      purchaseTime: purchaseTime,
      expiryTime: expiryTime,
    );
  }
}
