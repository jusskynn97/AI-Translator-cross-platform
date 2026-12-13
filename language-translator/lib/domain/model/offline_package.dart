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

  OfflinePackage copyWith({
    String? id,
    String? name,
    TranslationLanguage? fromLanguage,
    TranslationLanguage? toLanguage,
    PackageType? type,
    String? size,
    bool? isReady,
  }) {
    return OfflinePackage(
      id: id ?? this.id,
      name: name ?? this.name,
      fromLanguage: fromLanguage ?? this.fromLanguage,
      toLanguage: toLanguage ?? this.toLanguage,
      type: type ?? this.type,
      size: size ?? this.size,
      isReady: isReady ?? this.isReady,
    );
  }
}
