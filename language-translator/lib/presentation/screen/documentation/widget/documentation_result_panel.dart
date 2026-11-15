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
    this.onSpeakTap,
    this.onMoreTap,
    this.onCopyTap,
    this.onDownloadTap,
    this.onShareTap,
  });

  final String language;
  final String translatedText;
  final VoidCallback? onSpeakTap;
  final VoidCallback? onMoreTap;
  final VoidCallback? onCopyTap;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onShareTap;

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
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 5),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  language.toUpperCase(),
                  style: AppTypography.bold.copyWith(
                    fontSize: context.lp(12, tablet: 14),
                    height: 16 / 12,
                    color: AppColorsPalette.slate900,
                  ),
                ),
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

          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                SelectableText(
                  translatedText,
                  style: TextStyle(
                    fontSize: context.lp(16, tablet: 18),
                    height: 27 / 16,
                    color: AppColorsPalette.slate900,
                  ),
                ),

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
                  onPressed: () {},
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
