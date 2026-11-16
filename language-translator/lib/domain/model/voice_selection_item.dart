import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/enumeration/voice_gender.dart';
import 'package:flutter/foundation.dart';

@immutable
class VoiceSelectionItem {
  const VoiceSelectionItem({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.gender,
    required this.language,
  });

  final String id;
  final String name;
  final String countryCode;
  final VoiceGender gender;
  final TranslationLanguage language;
}
