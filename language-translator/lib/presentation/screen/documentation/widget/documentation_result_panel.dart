import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DocumentationResultPanel extends StatelessWidget {
  const DocumentationResultPanel({
    super.key,
    required this.language,
    required this.translatedText,
  });

  /// The language of the translated text
  final String language;

  /// The translated text to be displayed in the panel
  final String translatedText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          // Header section with language label and action buttons
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 5),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                // Language label
                Text(
                  language.toUpperCase(),
                  style: AppTypography.bold.copyWith(
                    fontSize: context.lp(12, tablet: 14),
                    height: 16 / 12,
                    color: AppColorsPalette.slate900,
                  ),
                ),
                // Action buttons (play sound and three dots)
                Row(
                  children: [
                    CommonButton.outline(
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.soundGray,
                        width: 15,
                      ),
                      onPressed: () {
                        // TODO: Handle play sound action
                      },
                    ),
                    CommonButton.outline(
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.threeDotGray,
                        width: 3,
                      ),
                      onPressed: () {
                        // TODO: Handle three dot action
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: AppColorsPalette.gray100, height: 1),

          // Content section with translated text and copy button
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                // Translated text displayed in a selectable text widget
                SelectableText(
                  translatedText,
                  style: TextStyle(
                    fontSize: context.lp(16, tablet: 18),
                    height: 27 / 16,
                    color: AppColorsPalette.slate900,
                  ),
                ),
                // Copy button to copy the translated text to clipboard
                CommonButton.outline(
                  text: context.l10n.copy,
                  iconSpacingFromText: 6,
                  textStyle: AppTypography.medium.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppColorsPalette.blue800,
                  ),
                  padding: const .symmetric(vertical: 6, horizontal: 16),
                  height: 34,
                  borderColor: AppColorsPalette.blue800,
                  onPressed: () {
                    // TODO: Implement copy to clipboard functionality
                  },
                  cornerRadius: 9999,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.copyBlue,
                    width: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
