import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/voice_selection_list.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class VoiceSelectionSection extends StatelessWidget {
  const VoiceSelectionSection({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.sourceVoices,
    required this.targetVoices,
  });

  final TranslationLanguage? sourceLanguage;
  final TranslationLanguage? targetLanguage;
  final List<VoiceSelectionItem> sourceVoices;
  final List<VoiceSelectionItem> targetVoices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        if (sourceLanguage != null && sourceVoices.isNotEmpty) ...[
          VoiceSelectionList(
            title: context.l10n.setting_language_voice_title(
              sourceLanguage!.displayName.toUpperCase(),
            ),
            voices: sourceVoices,
            isSource: true,
          ),
          const SizedBox(height: 32),
        ],
        if (targetLanguage != null && targetVoices.isNotEmpty) ...[
          VoiceSelectionList(
            title: context.l10n.setting_language_voice_title(
              targetLanguage!.displayName.toUpperCase(),
            ),
            voices: targetVoices,
            isSource: false,
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}
