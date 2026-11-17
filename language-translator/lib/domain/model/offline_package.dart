import 'package:ai_language_translator/utility/enumeration/package_type.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';

class OfflinePackage {
  final String id;
  final String name;
  final TranslationLanguage? fromLanguage;
  final TranslationLanguage? toLanguage;
  final PackageType type;
  final String size;
  final bool isReady;

  const OfflinePackage({
    required this.id,
    required this.name,
    this.fromLanguage,
    this.toLanguage,
    required this.type,
    required this.size,
    required this.isReady,
  });

  bool get isBiLanguage =>
      type == .translation && fromLanguage != null && toLanguage != null;
}
