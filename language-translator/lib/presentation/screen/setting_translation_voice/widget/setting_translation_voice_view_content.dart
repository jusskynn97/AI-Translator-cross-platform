import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/setting_translation_voice_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/voice_selection_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingTranslationVoiceViewContent extends StatelessWidget {
  const SettingTranslationVoiceViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        onBackPressed: () =>
            context.read<SettingTranslationVoiceNavigator>().goBack(),
      ),
      body: SingleChildScrollView(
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

              const VoiceSelectionSection(),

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
            onPressed: () {},
            cornerRadius: 16,
            width: .infinity,
          ),
          CommonButton.outline(
            text: context.l10n.back,
            onPressed: () {
              // TODO: Handle back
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
