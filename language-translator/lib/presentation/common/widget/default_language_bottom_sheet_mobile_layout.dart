import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_dropdown_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DefaultLanguageBottomSheetMobileLayout extends StatelessWidget {
  const DefaultLanguageBottomSheetMobileLayout({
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
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        Text(
          context.l10n.default_languages_title,
          textAlign: .center,
          style: AppTypography.bold.copyWith(
            fontSize: 20,
            height: 28 / 20,
            color: AppColorsPalette.slate900,
          ),
        ),
        SizedBox(height: context.lp(12, tablet: 16)),
        Text(
          context.l10n.default_languages_description,
          textAlign: .center,
          style: AppTypography.regular.copyWith(
            fontSize: 16,
            height: 24 / 16,
            color: AppColorsPalette.gray500,
          ),
        ),
        SizedBox(height: context.lp(24, tablet: 32)),
        Stack(
          clipBehavior: .none,
          children: [
            Padding(
              padding: const .only(right: 8),
              child: Column(
                children: [
                  _buildLanguageColumn(
                    label: context.l10n.default_languages_source_label,
                    language: sourceLanguage,
                    isSource: true,
                    buttonHeight: 56,
                    onChanged: onSourceChanged,
                    labelSize: 12,
                    labelHeight: 16 / 12,
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const .symmetric(horizontal: 16),
                    child: CommonButton.filled(
                      width: 40,
                      height: 40,
                      cornerRadius: 9999,
                      padding: .zero,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.swapWhite,
                        width: 20,
                        fit: .contain,
                      ),
                      onPressed: onSwap,
                    ),
                  ),
                  _buildLanguageColumn(
                    label: context.l10n.default_languages_target_label,
                    language: targetLanguage,
                    isSource: false,
                    buttonHeight: 56,
                    onChanged: onTargetChanged,
                    labelSize: 12,
                    labelHeight: 16 / 12,
                  ),
                ],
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
        Column(
          mainAxisSize: .min,
          spacing: context.lp(12, tablet: 16),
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
    required double buttonHeight,
    required ValueChanged<TranslationLanguage> onChanged,
    required double labelSize,
    required double labelHeight,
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
              fontSize: labelSize,
              height: labelHeight,
              color: AppColorsPalette.gray600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        DefaultLanguageDropdownButton(
          language: language,
          isSource: isSource,
          buttonHeight: buttonHeight,
          onLanguageSelected: onChanged,
        ),
      ],
    );
  }
}
