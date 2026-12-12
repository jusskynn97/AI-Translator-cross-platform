import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:dio/dio.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/network/data_source/translation_data_source.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TranslationRepository)
class TranslationRepositoryImpl implements TranslationRepository {
  TranslationRepositoryImpl(
    this._translationDataSource,
    this._mlKitTranslationService,
    this._connectivityService,
    this._preferences,
  );

  final SharedPreferences _preferences;
  final TranslationDataSource _translationDataSource;
  final MlKitTranslationService _mlKitTranslationService;
  final ConnectivityService _connectivityService;

  @override
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
    bool offlineOnly = false,
  }) async {
    final isOnline = !offlineOnly && await _connectivityService.isOnline;

    if (isOnline && NetworkConfiguration.apiUrl.isNotEmpty) {
      try {
        final request = TranslationTextRequestDto(
          text: text,
          sourceLanguage: sourceLanguage ?? 'auto',
          targetLanguage: targetLanguage,
        );
        final response = await _translationDataSource.translateText(
          request: request,
        );
        return .success(response);
      } on DioException catch (e) {
        final payload = e.response?.data;
        final failure = payload is Map ? payload['error'] : null;
        if ((sourceLanguage == null || sourceLanguage == 'auto') &&
            failure is Map &&
            failure['type'] == 'language_undetected') {
          final detected = await _mlKitTranslationService.identifyLanguage(
            text,
          );
          final fallback =
              detected ??
              (_preferences.getBool('ask_uncertain') == false ? 'en' : null);
          if (fallback != null && fallback != 'auto') {
            return translateText(
              text: text,
              sourceLanguage: fallback,
              targetLanguage: targetLanguage,
            );
          }
        }
        if (!{
          DioExceptionType.connectionError,
          DioExceptionType.connectionTimeout,
          DioExceptionType.receiveTimeout,
          DioExceptionType.sendTimeout,
        }.contains(e.type)) {
          return .error(e);
        }
      } catch (e) {
        return .error(e);
      }
    }

    return _translateOffline(
      text: text,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  Future<Result<TranslationResult>> _translateOffline({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final output = await _mlKitTranslationService.translate(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      final result = TranslationResult(
        requestId: const Uuid().v4(),
        sourceLanguage: output.sourceLanguageCode,
        targetLanguage: output.targetLanguageCode,
        translatedText: output.translatedText,
        cached: false,
        onDevice: true,
      );
      return .success(result);
    } catch (e) {
      return .error(e);
    }
  }

  @override
  Future<Result<OcrTranslationResult>> translateOcrBlocks({
    required List<OcrBlockRequestDto> blocks,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    var source = sourceLanguage;
    if (source == null || source == 'auto') {
      source = await _mlKitTranslationService.identifyLanguage(
        blocks.map((block) => block.text).join(' '),
      );
    }
    final translated = <OcrTranslatedBlock>[];
    var usedOffline = false;
    for (final block in blocks) {
      final result = await translateText(
        text: block.text,
        sourceLanguage: source,
        targetLanguage: targetLanguage,
      );
      switch (result) {
        case Success(data: final value):
          source ??= value.sourceLanguage;
          usedOffline = usedOffline || value.onDevice;
          translated.add(
            OcrTranslatedBlock.fromBboxMap(
              id: block.id,
              sourceText: block.text,
              translatedText: value.translatedText,
              bboxMap: block.bbox,
            ),
          );
        case Error(error: final error):
          return .error(error);
      }
    }
    return .success(
      OcrTranslationResult(
        sourceLanguage: source,
        targetLanguage: targetLanguage,
        provider: usedOffline ? 'mlkit' : 'cloudflare',
        blocks: translated,
      ),
    );
  }
}
