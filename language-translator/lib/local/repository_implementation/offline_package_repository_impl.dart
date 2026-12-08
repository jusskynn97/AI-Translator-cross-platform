import 'dart:async';

import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/domain/repository/offline_package_repository.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: OfflinePackageRepository)
class OfflinePackageRepositoryImpl implements OfflinePackageRepository {
  OfflinePackageRepositoryImpl(this._mlKitTranslationService);

  final MlKitTranslationService _mlKitTranslationService;

  @override
  Future<Result<List<OfflinePackage>>> getOfflinePackages() async {
    try {
      final supportedLangs = <({TranslationLanguage lang, dynamic mlLang})>[];

      for (final lang in TranslationLanguage.values) {
        final mlLang = _mlKitTranslationService.mapToTranslateLanguage(
          lang.code,
        );
        if (mlLang != null) {
          supportedLangs.add((lang: lang, mlLang: mlLang));
        }
      }

      final downloadedResults = await Future.wait(
        supportedLangs.map(
          (item) => _mlKitTranslationService.isModelDownloaded(item.mlLang),
        ),
      );

      final packages = <OfflinePackage>[];
      for (var i = 0; i < supportedLangs.length; i++) {
        final item = supportedLangs[i];
        final isDownloaded = downloadedResults[i];
        packages.add(
          OfflinePackage(
            id: 'trans_${item.lang.code}',
            name: item.lang.displayName,
            toLanguage: item.lang,
            type: .translation,
            size: '30 MB',
            isReady: isDownloaded,
          ),
        );
      }

      return .success(packages);
    } catch (e) {
      return .error(e);
    }
  }

  @override
  Future<Result<void>> downloadPackage(
    OfflinePackage package, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      if (package.type == .translation && package.toLanguage != null) {
        final mlLang = _mlKitTranslationService.mapToTranslateLanguage(
          package.toLanguage!.code,
        );
        if (mlLang != null) {
          onProgress?.call(0.05);
          var currentProgress = 0.05;
          var isCompleted = false;

          // Smooth animated progress ticker advancing towards 95%
          final timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
            if (isCompleted) {
              t.cancel();
              return;
            }
            if (currentProgress < 0.95) {
              final step = (0.95 - currentProgress) * 0.04 + 0.003;
              currentProgress += step;
              onProgress?.call(currentProgress.clamp(0.0, 0.95));
            }
          });

          // Trigger download in background
          final downloadFuture = _mlKitTranslationService.downloadModel(mlLang);
          bool? downloadFutureSuccess;
          downloadFuture
              .then((success) {
                downloadFutureSuccess = success;
              })
              .catchError((_) {
                downloadFutureSuccess = false;
              });

          // Monitor download completion via Future and polling disk check
          var downloaded = false;
          final startTime = DateTime.now();

          while (!downloaded &&
              DateTime.now().difference(startTime).inSeconds < 60) {
            final isDiskDownloaded = await _mlKitTranslationService
                .isModelDownloaded(mlLang);
            if (isDiskDownloaded) {
              downloaded = true;
              break;
            }

            if (downloadFutureSuccess != null) {
              if (downloadFutureSuccess == true) {
                downloaded = true;
              }
              break;
            }

            await Future<void>.delayed(const Duration(milliseconds: 200));
          }

          isCompleted = true;
          timer.cancel();

          // Final verification check
          if (!downloaded) {
            downloaded = await _mlKitTranslationService.isModelDownloaded(
              mlLang,
            );
          }

          if (!downloaded) {
            return .error(
              StateError('Failed to download model for ${package.name}'),
            );
          }

          // Smoothly animate the last stretch from currentProgress to 100%
          for (var p = currentProgress; p < 1.0; p += 0.05) {
            onProgress?.call(p.clamp(0.0, 1.0));
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
          onProgress?.call(1.0);
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }
      return const .success(null);
    } catch (e) {
      return .error(e);
    }
  }

  @override
  Future<Result<void>> deletePackage(OfflinePackage package) async {
    try {
      if (package.type == .translation && package.toLanguage != null) {
        final mlLang = _mlKitTranslationService.mapToTranslateLanguage(
          package.toLanguage!.code,
        );
        if (mlLang != null) {
          await _mlKitTranslationService.deleteModel(mlLang);
        }
      }
      return const .success(null);
    } catch (e) {
      return .error(e);
    }
  }
}
