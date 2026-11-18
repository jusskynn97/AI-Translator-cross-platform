import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_dropdown_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DefaultLanguageBottomSheetTabletLayout extends StatelessWidget {
  const DefaultLanguageBottomSheetTabletLayout({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
    required this.onCancel,
    required this.onSave,
  });

  final TranslationLanguage sourceLanguage;
  final TranslationLanguage targetLanguage;
  final ValueChanged<TranslationLanguage> onSourceChanged;
  final ValueChanged<TranslationLanguage> onTargetChanged;
  final VoidCallback onSwap;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        Text(
          context.l10n.default_languages_title,
          textAlign: .center,
          style: AppTypography.bold.copyWith(
            fontSize: 28,
            height: 36 / 28,
            color: AppColorsPalette.slate900,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.default_languages_description,
          textAlign: .center,
          style: AppTypography.regular.copyWith(
            fontSize: 16.0,
            height: 24 / 16,
            color: AppColorsPalette.gray500,
          ),
        ),
        SizedBox(height: context.lp(24, tablet: 32)),
        Row(
          crossAxisAlignment: .end,
          children: [
            Expanded(
              child: _buildLanguageColumn(
                label: context.l10n.default_languages_source_label,
                language: sourceLanguage,
                isSource: true,
                onChanged: onSourceChanged,
              ),
            ),
            Padding(
              padding: const .symmetric(horizontal: 16),
              child: CommonButton.filled(
                width: 50,
                height: 50,
                cornerRadius: 9999,
                padding: .zero,
                leadingIcon: Image.asset(
                  AssetConstant.icon.swapWhite,
                  width: 25,
                  fit: .contain,
                ),
                onPressed: onSwap,
              ),
            ),
            Expanded(
              child: _buildLanguageColumn(
                label: context.l10n.default_languages_target_label,
                language: targetLanguage,
                isSource: false,
                onChanged: onTargetChanged,
              ),
            ),
          ],
        ),
        SizedBox(height: context.lp(20, tablet: 24)),
        Text(
          context.l10n.default_languages_note,
          style: AppTypography.regular.copyWith(
            fontSize: 14,
            height: 22.8 / 14,
            color: AppColorsPalette.gray500,
          ),
        ),
        SizedBox(height: context.lp(32, tablet: 40)),
        if (isLandscape)
          Row(
            children: [
              Expanded(
                child: CommonButton.outline(
                  text: context.l10n.cancel,
                  onPressed: onCancel,
                  cornerRadius: 16,
                  width: .infinity,
                  borderColor: AppColorsPalette.gray250,
                  textStyle: AppTypography.semiBold.copyWith(
                    fontSize: 16,
                    height: 24 / 16,
                    color: AppColorsPalette.gray600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CommonButton.filled(
                  text: context.l10n.default_languages_save_changes,
                  onPressed: onSave,
                  cornerRadius: 16,
                  width: .infinity,
                ),
              ),
            ],
          )
        else
          Column(
            mainAxisSize: .min,
            spacing: 16,
            children: [
              CommonButton.filled(
                text: context.l10n.default_languages_save_changes,
                onPressed: onSave,
                cornerRadius: 16,
                width: .infinity,
              ),
              CommonButton.outline(
                text: context.l10n.cancel,
                onPressed: onCancel,
                cornerRadius: 16,
                width: .infinity,
                borderColor: AppColorsPalette.gray250,
                textStyle: AppTypography.semiBold.copyWith(
                  fontSize: 16,
                  height: 24 / 16,
                  color: AppColorsPalette.gray600,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildLanguageColumn({
    required String label,
    required TranslationLanguage language,
    required bool isSource,
    required ValueChanged<TranslationLanguage> onChanged,
  }) {
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        Padding(
          padding: const .only(left: 4, bottom: 8),
          child: Text(
            label,
            style: AppTypography.semiBold.copyWith(
              fontSize: 14,
              height: 20 / 14,
              color: AppColorsPalette.gray500,
              letterSpacing: 0.5,
            ),
          ),
        ),
        DefaultLanguageDropdownButton(
          language: language,
          isSource: isSource,
          buttonHeight: 50,
          onLanguageSelected: onChanged,
          labelFontSize: 18,
          labelHeight: 28 / 18,
        ),
      ],
    );
  }
}
