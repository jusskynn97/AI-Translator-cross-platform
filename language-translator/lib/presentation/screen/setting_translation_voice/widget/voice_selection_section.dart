import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/voice_selection_list.dart';
import 'package:ai_language_translator/utility/constant/voice_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class VoiceSelectionSection extends StatelessWidget {
  const VoiceSelectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        VoiceSelectionList(
          // TODO: Replace with real data
          title: context.l10n.setting_language_voice_title(
            VoiceConstant.englishVoices[0].language.displayName.toUpperCase(),
          ),
          voices: VoiceConstant.englishVoices,
        ),
        const SizedBox(height: 32),
        VoiceSelectionList(
          // TODO: Replace with real data
          title: context.l10n.setting_language_voice_title(
            VoiceConstant.vietnameseVoices[0].language.displayName
                .toUpperCase(),
          ),
          voices: VoiceConstant.vietnameseVoices,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
