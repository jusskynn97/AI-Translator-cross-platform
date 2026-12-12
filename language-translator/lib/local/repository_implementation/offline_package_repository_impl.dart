import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/domain/repository/offline_package_repository.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: OfflinePackageRepository)
class OfflinePackageRepositoryImpl implements OfflinePackageRepository {
  OfflinePackageRepositoryImpl(this._models, this._preferences);

  final MlKitTranslationService _models;
  final SharedPreferences _preferences;
  final Set<String> _activeModels = {};

  @override
  Future<Result<List<OfflinePackage>>> getOfflinePackages() async {
    try {
      final modelCodes = <String>{};
      final packages = <Future<OfflinePackage>>[];
      for (final language in TranslationLanguage.values) {
        final model = _models.mapToTranslateLanguage(language.code);
        if (model == null || !modelCodes.add(model.bcpCode)) continue;
        packages.add(
          (() async => OfflinePackage(
            id: 'trans_${language.code}',
            name: language.displayName,
            toLanguage: language,
            type: .translation,
            size: '≈ 30 MB',
            isReady: await _models.isModelDownloaded(model),
          ))(),
        );
      }
      return .success(await Future.wait(packages));
    } catch (error) {
      return .error(error);
    }
  }

  @override
  Future<Result<void>> downloadPackage(
    OfflinePackage package, {
    void Function(double progress)? onProgress,
  }) async {
    final model = _models.mapToTranslateLanguage(
      package.toLanguage?.code ?? '',
    );
    if (model == null || !_activeModels.add(model.bcpCode)) {
      return .error(
        StateError(
          'This translation model is unavailable or already being changed.',
        ),
      );
    }
    try {
      final wifiOnly = _preferences.getBool('download_wifi_only') ?? true;
      if (wifiOnly &&
          !(await Connectivity().checkConnectivity()).contains(
            ConnectivityResult.wifi,
          )) {
        return .error(
          const FormatException('Connect to Wi-Fi to download this model.'),
        );
      }
      await _models.downloadModel(model, isWifiRequired: wifiOnly);
      if (!await _models.isModelDownloaded(model)) {
        return .error(
          StateError('The translation model could not be downloaded.'),
        );
      }
      onProgress?.call(1);
      return const .success(null);
    } catch (error) {
      return .error(error);
    } finally {
      _activeModels.remove(model.bcpCode);
    }
  }

  @override
  Future<Result<void>> deletePackage(OfflinePackage package) async {
    final model = _models.mapToTranslateLanguage(
      package.toLanguage?.code ?? '',
    );
    if (model == null || !_activeModels.add(model.bcpCode)) {
      return .error(
        StateError(
          'This translation model is unavailable or already being changed.',
        ),
      );
    }
    try {
      await _models.deleteModel(model);
      if (await _models.isModelDownloaded(model)) {
        return .error(StateError('Could not remove this translation model.'));
      }
      return const .success(null);
    } catch (error) {
      return .error(error);
    } finally {
      _activeModels.remove(model.bcpCode);
    }
  }
}
