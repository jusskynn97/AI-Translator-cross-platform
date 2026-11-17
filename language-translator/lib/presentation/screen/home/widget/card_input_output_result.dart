import 'package:ai_language_translator/presentation/common/widget/clickable_text.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CardInputOutputResult extends StatelessWidget {
  const CardInputOutputResult({
    super.key,
    required this.language,
    required this.textContent,
    required this.isInput,
    this.onClearInput,
    this.onTapTextContent,
    this.isLandscape = false,
  });

  final String language;
  final String textContent;
  final bool isInput;
  final VoidCallback? onClearInput;
  final VoidCallback? onTapTextContent;
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250),
      ),
      child: Column(
        children: [
          // Language & clear button
          Padding(
            padding: context.edgeInsets(
              horizontal: context.lp(16, tablet: 12),
              top: isInput ? 0 : 12,
              bottom: isInput ? 0 : 4,
            ),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  language,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(12, tablet: isLandscape ? 16 : 14),
                    height: 16 / 12,
                    letterSpacing: 0.6,
                    color: AppColorsPalette.gray850,
                  ),
                ),
                if (isInput)
                  ClickableText(
                    onTap: onClearInput ?? () {},
                    text: context.l10n.home_clear_button,
                    style: AppTypography.regular.copyWith(
                      fontSize: context.lp(14, tablet: isLandscape ? 18 : 16),
                      height: 20 / 14,
                      letterSpacing: 0.6,
                      color: AppColorsPalette.blue800,
                    ),
                    hitPadding: context.edgeInsets(vertical: 12, left: 12),
                  ),
              ],
            ),
          ),
          // Text box
          Padding(
            padding: context.edgeInsets(
              horizontal: context.lp(16, tablet: 12),
              top: isInput ? 8 : 16,
            ),
            child: GestureDetector(
              onTap: onTapTextContent,
              behavior: .opaque,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: .circular(8),
                  color: isInput
                      ? AppColorsPalette.gray100
                      : AppColorsPalette.blue50,
                ),
                width: .infinity,
                height: context.h(100),
                padding: const .all(16),
                child: SingleChildScrollView(
                  child: Text(
                    textContent,
                    style: AppTypography.regular.copyWith(
                      fontSize: context.lp(16, tablet: isLandscape ? 20 : 18),
                      height: 1.5,
                      color: isInput
                          ? AppColorsPalette.slate700
                          : AppColorsPalette.blue900,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Action Button
          Padding(
            padding: context.edgeInsets(
              horizontal: context.lp(16, tablet: 12),
              bottom: 12,
            ),
            child: Row(
              mainAxisAlignment: isInput ? .end : .spaceBetween,
              children: [
                if (isInput)
                  Row(
                    children: [
                      _actionButton(
                        context: context,
                        isInput: isInput,
                        onPressed: () {},
                        icon: AssetConstant.icon.copyGray,
                      ),
                      _actionButton(
                        context: context,
                        isInput: isInput,
                        onPressed: () {},
                        icon: AssetConstant.icon.soundGray,
                      ),
                    ],
                  )
                else
                  Expanded(
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Row(
                          children: [
                            _actionButton(
                              context: context,
                              isInput: isInput,
                              onPressed: () {},
                              icon: AssetConstant.icon.copyBlue,
                            ),
                            _actionButton(
                              context: context,
                              isInput: isInput,
                              onPressed: () {},
                              icon: AssetConstant.icon.soundBlue,
                            ),
                          ],
                        ),
                        CommonButton.outline(
                          width: 30,
                          height: 30,
                          padding: .zero,
                          borderColor: AppColorsPalette.transparent,
                          borderWidth: 0,
                          leadingIcon: Image.asset(
                            isInput
                                ? AssetConstant.icon.threeDotGray
                                : AssetConstant.icon.threeDotBlue,
                            height: context.lp(
                              13,
                              tablet: isLandscape ? 17 : 15,
                            ),
                            fit: .contain,
                          ),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required BuildContext context,
    required bool isInput,
    required VoidCallback onPressed,
    required String icon,
  }) {
    return CommonButton.outline(
      width: 30,
      height: 30,
      padding: .zero,
      borderColor: AppColorsPalette.transparent,
      borderWidth: 0,
      leadingIcon: Image.asset(
        icon,
        width: context.lp(14, tablet: isLandscape ? 18 : 16),
        fit: .contain,
      ),
      onPressed: onPressed,
    );
  }
}
