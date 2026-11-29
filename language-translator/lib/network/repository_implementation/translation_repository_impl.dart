import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/network/data_source/translation_data_source.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

@LazySingleton(as: TranslationRepository)
class TranslationRepositoryImpl implements TranslationRepository {
  TranslationRepositoryImpl(this._translationDataSource);

  final TranslationDataSource _translationDataSource;

  @override
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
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
}
