import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class IntroductionPanel extends StatelessWidget {
  const IntroductionPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        border: .all(color: AppColorsPalette.gray250, width: 1),
        borderRadius: .circular(24),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 3,
            color: AppColorsPalette.black.withValues(alpha: 0.1),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            AssetConstant.image.conversationImage,
            width: context.lp(300, tablet: 300, smallMobile: 250),
          ),
          Padding(
            padding: const .only(left: 35, right: 35, bottom: 24),
            child: Column(
              spacing: 8,
              children: [
                Text(
                  context.l10n.conversation_mode,
                  style: AppTypography.bold.copyWith(
                    fontSize: context.lp(28, tablet: 30, smallMobile: 24),
                    height: 34 / 28,
                    color: AppColorsPalette.slate900,
                  ),
                  textAlign: .center,
                ),
                Text(
                  context.l10n.conversation_talk_naturally,
                  style: AppTypography.regular.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppColorsPalette.gray850,
                  ),
                  textAlign: .center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
