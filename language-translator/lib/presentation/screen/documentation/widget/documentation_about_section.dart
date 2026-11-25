import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DocumentationAboutSection extends StatelessWidget {
  const DocumentationAboutSection({super.key, this.isLandscape = false});
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      spacing: 16,
      children: [
        // About section with title and description
        Column(
          crossAxisAlignment: .start,
          spacing: 6,
          children: [
            Text(
              context.l10n.documentation_about_title,
              style: AppTypography.bold.copyWith(
                fontSize: context.lp(18, tablet: 22),
                height: 24 / 18,
                color: AppColorsPalette.slate900,
              ),
            ),
            Text(
              context.l10n.documentation_about_description,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(14, tablet: 16),
                height: 20 / 14,
                color: AppColorsPalette.gray850,
              ),
            ),
          ],
        ),

        if (!isLandscape)
          // Portrait layout with feature items in a column
          Column(
            spacing: 16,
            children: [
              // List Feature Items
              _FeatureItem(
                imageAsset: AssetConstant.icon.document,
                titleKey: context.l10n.documentation_supported_title,
                descKey: context.l10n.documentation_supported_description,
              ),
              _FeatureItem(
                imageAsset: AssetConstant.icon.textIcon,
                titleKey: context.l10n.documentation_text_only_title,
                descKey: context.l10n.documentation_text_only_description,
              ),
              _FeatureItem(
                imageAsset: AssetConstant.icon.copyBlue,
                titleKey: context.l10n.documentation_output_title,
                descKey: context.l10n.documentation_output_description,
              ),
            ],
          )
        else
          // Landscape layout with feature items in a row
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.document,
                  titleKey: context.l10n.documentation_supported_title,
                  descKey: context.l10n.documentation_supported_description,
                ),
              ),
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.textIcon,
                  titleKey: context.l10n.documentation_text_only_title,
                  descKey: context.l10n.documentation_text_only_description,
                ),
              ),
              Expanded(
                child: _FeatureItem(
                  imageAsset: AssetConstant.icon.copyBlue,
                  titleKey: context.l10n.documentation_output_title,
                  descKey: context.l10n.documentation_output_description,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.imageAsset,
    required this.titleKey,
    required this.descKey,
  });

  /// The asset path for the feature icon
  final String imageAsset;

  /// The title of the feature
  final String titleKey;

  /// The description of the feature
  final String descKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .start,
      spacing: 14,
      children: [
        // Feature icon displayed in a circular container
        SizedBox.square(
          dimension: context.r(32),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColorsPalette.lavender50,
              shape: .circle,
            ),
            child: Center(
              child: Image.asset(
                imageAsset,
                height: context.h(13),
                fit: .contain,
              ),
            ),
          ),
        ),

        // Content (Title & Description)
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text(
                titleKey,
                style: AppTypography.semiBold.copyWith(
                  fontSize: context.lp(15, tablet: 18),
                  height: 20 / 15,
                  color: AppColorsPalette.slate900,
                ),
              ),
              Text(
                descKey,
                style: AppTypography.regular.copyWith(
                  fontSize: context.lp(13, tablet: 15),
                  height: 18 / 13,
                  color: AppColorsPalette.gray850,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
