import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ActivityItem extends StatelessWidget {
  const ActivityItem({
    super.key,
    required this.isFavorite,
    required this.sourceText,
    required this.targetText,
    required this.languagePair,
    required this.timeAgo,
  });

  // TODO: Replace with actual favorite status
  final bool isFavorite;
  final String sourceText;
  final String targetText;
  final String languagePair;
  final String timeAgo;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: .circular(16),
      clipBehavior: .antiAlias,
      child: InkWell(
        splashColor: AppColorsPalette.blue50,
        highlightColor: AppColorsPalette.blue50,
        onTap: () {
          // TODO: Handle item tap action
        },
        child: Ink(
          padding: context.edgeInsets(all: 16),
          decoration: BoxDecoration(
            borderRadius: .circular(16),
            color: AppColorsPalette.white,
            border: .all(color: AppColorsPalette.gray250, width: 1),
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Row(
                crossAxisAlignment: .start,
                children: [
                  Expanded(
                    child: Text(
                      // TODO: Replace with actual source text
                      sourceText,
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: AppTypography.regular.copyWith(
                        fontSize: context.lp(14, tablet: 16),
                        height: 20 / 14,
                        color: AppColorsPalette.slate900,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: .min,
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
                          isFavorite
                              ? AssetConstant.icon.starBlue
                              : AssetConstant.icon.starGray,
                          width: 15,
                        ),
                        onPressed: () {
                          // TODO: Handle favorite action
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                // TODO: Replace with actual target text
                targetText,
                maxLines: 2,
                overflow: .ellipsis,
                style: AppTypography.medium.copyWith(
                  fontSize: context.lp(14, tablet: 16),
                  height: 20 / 14,
                  color: AppColorsPalette.blue900,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text(
                    // TODO: Replace with actual language pair
                    languagePair,
                    style: AppTypography.regular.copyWith(
                      fontSize: context.lp(12, tablet: 14),
                      color: AppColorsPalette.lavender300,
                    ),
                  ),
                  Text(
                    // TODO: Replace with actual time
                    timeAgo,
                    style: AppTypography.regular.copyWith(
                      fontSize: context.lp(12, tablet: 14),
                      color: AppColorsPalette.lavender300,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
