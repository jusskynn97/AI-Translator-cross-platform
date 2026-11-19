import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HowItWorkPanel extends StatelessWidget {
  const HowItWorkPanel({super.key, required this.isLandscape});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: .start,
          spacing: 6,
          children: [
            Text(
              context.l10n.conversation_how_it_work,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(11, tablet: 13),
                height: 16.5 / 11,
                letterSpacing: 2.2,
                color: AppColorsPalette.gray850,
              ),
            ),
          ],
        ),

        if (!isLandscape)
          Column(
            spacing: 16,
            children: [
              // List Feature Items
              _FeatureItem(
                imageAsset: AssetConstant.icon.translate,
                titleKey: context.l10n.conversation_choose_language,
              ),
              _FeatureItem(
                imageAsset: AssetConstant.icon.micBlue,
                titleKey: context.l10n.conversation_start_speak,
              ),
              _FeatureItem(
                imageAsset: AssetConstant.icon.dailyLife,
                titleKey: context.l10n.conversation_translation_appear,
              ),
            ],
          )
        else
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.translate,
                  titleKey: context.l10n.conversation_choose_language,
                ),
              ),
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.micBlue,
                  titleKey: context.l10n.conversation_start_speak,
                ),
              ),
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.dailyLife,
                  titleKey: context.l10n.conversation_translation_appear,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.imageAsset, required this.titleKey});

  final String imageAsset;
  final String titleKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .center,
      spacing: 16,
      children: [
        SizedBox.square(
          dimension: context.r(40),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColorsPalette.lavender50,
              shape: .circle,
            ),
            child: Center(
              child: Image.asset(
                imageAsset,
                height: context.h(18),
                fit: .contain,
              ),
            ),
          ),
        ),

        // Content (Title & Description)
        Expanded(
          child: Text(
            titleKey,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(17, tablet: 18, smallMobile: 15),
              height: 21.3 / 17,
              color: AppColorsPalette.slate900,
            ),
          ),
        ),
      ],
    );
  }
}
