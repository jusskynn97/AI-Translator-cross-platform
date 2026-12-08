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
  );

  final TranslationDataSource _translationDataSource;
  final MlKitTranslationService _mlKitTranslationService;
  final ConnectivityService _connectivityService;

  @override
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    final isOnline = await _connectivityService.isOnline;

    if (isOnline) {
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
        requestId: 'offline_${DateTime.now().millisecondsSinceEpoch}',
        sourceLanguage: output.sourceLanguageCode,
        targetLanguage: output.targetLanguageCode,
        translatedText: output.translatedText,
        cached: false,
      );
      return .success(result);
    } catch (e) {
      return .error(e);
    }
  }
}
