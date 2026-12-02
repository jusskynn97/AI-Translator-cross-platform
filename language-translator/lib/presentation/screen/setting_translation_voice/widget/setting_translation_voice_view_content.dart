import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/setting_translation_voice_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_state.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/voice_selection_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingTranslationVoiceViewContent extends StatelessWidget {
  const SettingTranslationVoiceViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColorsPalette.gray50,
      child: SingleChildScrollView(
        child: SafeArea(
          minimum: .symmetric(
            horizontal: context.lp(20, tablet: 80),
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                context.l10n.setting_choose_voice,
                style: AppTypography.regular.copyWith(
                  fontSize: 16,
                  height: 24 / 16,
                  color: AppColorsPalette.gray850,
                ),
              ),
              const SizedBox(height: 32),

              BlocSelector<
                SettingTranslationVoiceViewModel,
                SettingTranslationVoiceState,
                (
                  TranslationLanguage?,
                  TranslationLanguage?,
                  List<VoiceSelectionItem>,
                  List<VoiceSelectionItem>,
                )
              >(
                selector: (state) => (
                  state.sourceLanguage,
                  state.targetLanguage,
                  state.sourceVoices,
                  state.targetVoices,
                ),
                builder: (context, state) {
                  final (
                    sourceLanguage,
                    targetLanguage,
                    sourceVoices,
                    targetVoices,
                  ) = state;
                  return VoiceSelectionSection(
                    sourceLanguage: sourceLanguage,
                    targetLanguage: targetLanguage,
                    sourceVoices: sourceVoices,
                    targetVoices: targetVoices,
                  );
                },
              ),

              Center(child: _buildBottomButtons(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Column(
        spacing: 12,
        children: [
          CommonButton.filled(
            text: context.l10n.setting_save_voice,
            onPressed: () {
              context.read<SettingTranslationVoiceNavigator>().goBack();
            },
            cornerRadius: 16,
            width: .infinity,
          ),
          CommonButton.outline(
            text: context.l10n.back,
            onPressed: () {
              context.read<SettingTranslationVoiceNavigator>().goBack();
            },
            cornerRadius: 16,
            width: .infinity,
            borderColor: AppColorsPalette.gray300,
            textStyle: AppTypography.semiBold.copyWith(
              color: AppColorsPalette.gray700,
            ),
          ),
        ],
      ),
    );
  }
}
