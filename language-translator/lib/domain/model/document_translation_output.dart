import 'package:ai_language_translator/domain/model/document_file.dart';

class DocumentTranslationOutput {
  const DocumentTranslationOutput({
    required this.file,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final DocumentFile file;
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
}
