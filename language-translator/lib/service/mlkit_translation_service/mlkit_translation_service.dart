import 'dart:async';

import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:injectable/injectable.dart';

class MlKitTranslationOutput {
  const MlKitTranslationOutput({
    required this.translatedText,
    required this.sourceLanguageCode,
    required this.targetLanguageCode,
  });

  final String translatedText;
  final String sourceLanguageCode;
  final String targetLanguageCode;
}

@lazySingleton
class MlKitTranslationService {
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  /// Special alias mapping for language codes that differ between app conventions
  /// and Google ML Kit's BCP-47 codes (e.g. Filipino 'fil' -> Tagalog 'tl').
  /// All other 59 supported languages (en, vi, ja, ko, fr, de, es, ar, hi, ru, etc.)
  /// are matched dynamically via [TranslateLanguage.values].
  static const Map<String, TranslateLanguage> _specialCodeMap = {
    'fil': .tagalog,
  };

  /// Checks whether a given language code is supported for offline translation.
  bool isLanguageSupported(String code) {
    return mapToTranslateLanguage(code) != null;
  }

  /// Maps language code or name to Google ML Kit's [TranslateLanguage].
  /// Supports:
  /// - Direct lookup in [_specialCodeMap] (dialects, ISO-639-2/3 codes)
  /// - Base ISO-639-1 prefix matching (e.g. 'en-US' -> 'en')
  /// - ML Kit's [TranslateLanguage.bcpCode]
  /// - ML Kit's [TranslateLanguage.name]
  TranslateLanguage? mapToTranslateLanguage(String code) {
    final lower = code.toLowerCase().trim();
    if (lower == 'zh-tw') return null;
    if (_specialCodeMap.containsKey(lower)) {
      return _specialCodeMap[lower];
    }
    final prefix = lower.split('-')[0].split('_')[0];
    for (final lang in TranslateLanguage.values) {
      if (lang.bcpCode.toLowerCase() == prefix ||
          lang.bcpCode.toLowerCase() == lower ||
          lang.name.toLowerCase() == lower) {
        return lang;
      }
    }
    return null;
  }

  /// Identifies the language of [text] on-device.
  /// Returns the language code (e.g. 'en', 'vi') or null if undetermined.
  Future<String?> identifyLanguage(String text) async {
    try {
      final identifier = LanguageIdentifier(confidenceThreshold: 0.5);
      try {
        final languageCode = await identifier.identifyLanguage(text);
        if (languageCode.isEmpty || languageCode == 'und') {
          return null;
        }
        return languageCode;
      } finally {
        await identifier.close();
      }
    } catch (_) {
      return null;
    }
  }

  /// Checks whether the offline model for [language] is downloaded.
  Future<bool> isModelDownloaded(TranslateLanguage language) async {
    try {
      return await _modelManager.isModelDownloaded(language.bcpCode);
    } catch (_) {
      return false;
    }
  }

  /// Downloads the offline model for [language].
  Future<bool> downloadModel(
    TranslateLanguage language, {
    bool isWifiRequired = false,
  }) async {
    try {
      return await _modelManager.downloadModel(
        language.bcpCode,
        isWifiRequired: isWifiRequired,
      );
    } catch (_) {
      return false;
    }
  }

  /// Deletes the offline model for [language] from the device.
  Future<bool> deleteModel(TranslateLanguage language) async {
    try {
      return await _modelManager.deleteModel(language.bcpCode);
    } catch (_) {
      return false;
    }
  }

  /// Translates text on-device using Google ML Kit.
  Future<MlKitTranslationOutput> translate({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    final target = mapToTranslateLanguage(targetLanguage);
    if (target == null) {
      throw UnsupportedError(
        'Target language "$targetLanguage" is not supported for offline translation.',
      );
    }

    TranslateLanguage? source;
    final isExplicitSource =
        sourceLanguage != null &&
        sourceLanguage.isNotEmpty &&
        sourceLanguage != 'auto';

    if (isExplicitSource) {
      source = mapToTranslateLanguage(sourceLanguage);
      if (source == null) {
        throw UnsupportedError(
          'Source language "$sourceLanguage" is not supported for offline translation.',
        );
      }
    } else {
      // Auto-detect source language on-device
      final detectedCode = await identifyLanguage(text);
      if (detectedCode != null) {
        source = mapToTranslateLanguage(detectedCode);
      }
      if (source == null) {
        throw StateError(
          'Could not determine a supported source language for offline translation.',
        );
      }
    }

    // If source and target are identical, return text directly
    if (source == target) {
      return MlKitTranslationOutput(
        translatedText: text,
        sourceLanguageCode: isExplicitSource ? sourceLanguage : source.bcpCode,
        targetLanguageCode: targetLanguage,
      );
    }

    // Verify both models are downloaded
    final isSourceDownloaded = await isModelDownloaded(source);
    final isTargetDownloaded = await isModelDownloaded(target);

    if (!isSourceDownloaded || !isTargetDownloaded) {
      final missing = <String>[];
      if (!isSourceDownloaded) missing.add(source.name);
      if (!isTargetDownloaded) missing.add(target.name);
      throw StateError(
        'Offline translation package for [${missing.join(', ')}] is not downloaded. Download the language pack in Settings while online.',
      );
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: target,
    );
    try {
      final translated = await translator.translateText(text);
      return MlKitTranslationOutput(
        translatedText: translated,
        sourceLanguageCode: isExplicitSource ? sourceLanguage : source.bcpCode,
        targetLanguageCode: targetLanguage,
      );
    } finally {
      await translator.close();
    }
  }

  /// Translates multiple OCR blocks with one translator instance.
  Future<List<MlKitTranslationOutput>> translateMany({
    required List<String> texts,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (texts.isEmpty) return const [];

    final source = mapToTranslateLanguage(sourceLanguage);
    final target = mapToTranslateLanguage(targetLanguage);
    if (source == null) {
      throw UnsupportedError(
        'Source language "$sourceLanguage" is not supported for offline translation.',
      );
    }
    if (target == null) {
      throw UnsupportedError(
        'Target language "$targetLanguage" is not supported for offline translation.',
      );
    }

    if (source == target) {
      return texts
          .map(
            (text) => MlKitTranslationOutput(
              translatedText: text,
              sourceLanguageCode: sourceLanguage,
              targetLanguageCode: targetLanguage,
            ),
          )
          .toList();
    }

    final downloaded = await Future.wait([
      isModelDownloaded(source),
      isModelDownloaded(target),
    ]);
    if (!downloaded[0] || !downloaded[1]) {
      final missing = <String>[];
      if (!downloaded[0]) missing.add(source.name);
      if (!downloaded[1]) missing.add(target.name);
      throw StateError(
        'Offline translation package for [${missing.join(', ')}] is not downloaded. Download the language pack in Settings while online.',
      );
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: target,
    );
    try {
      final outputs = <MlKitTranslationOutput>[];
      for (final text in texts) {
        outputs.add(
          MlKitTranslationOutput(
            translatedText: await translator.translateText(text),
            sourceLanguageCode: sourceLanguage,
            targetLanguageCode: targetLanguage,
          ),
        );
      }
      return outputs;
    } finally {
      await translator.close();
    }
  }
}
