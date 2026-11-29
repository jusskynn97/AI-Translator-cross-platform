import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class TranslationRepository {
  Future<Result<TranslationResult>> translateText({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  });
}
