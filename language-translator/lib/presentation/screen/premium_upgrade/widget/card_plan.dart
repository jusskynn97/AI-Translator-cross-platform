import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CardPlan extends StatelessWidget {
  const CardPlan({
    super.key,
    this.isSelected = false,
    this.isAnnual = false,
    this.isLandscape = false,
    required this.onPressed,
  });

  final bool isSelected;
  final bool isAnnual;
  final bool isLandscape;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: .opaque,
      child: Stack(
        children: [
          // Card frame
          Container(
            height: context.lp(100, tablet: isLandscape ? 110 : 105),
            padding: const .all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColorsPalette.blue50
                  : AppColorsPalette.white,
              borderRadius: .circular(16),
              border: .all(
                color: isSelected
                    ? AppColorsPalette.blue800
                    : AppColorsPalette.gray250,
                width: isSelected ? 2 : 1,
              ),
            ),
            // Content paln
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                // Plan name
                Row(
                  spacing: 12,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: .circle,
                        border: .all(
                          color: isSelected
                              ? AppColorsPalette.blue800
                              : AppColorsPalette.gray500,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: .circle,
                            color: isSelected
                                ? AppColorsPalette.blue800
                                : AppColorsPalette.transparent,
                          ),
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: .scaleDown,
                      child: Text(
                        isAnnual
                            ? context.l10n.premium_upgrade_annual
                            : context.l10n.premium_upgrade_monthly,
                        style: AppTypography.semiBold.copyWith(
                          fontSize: context.lp(
                            16,
                            tablet: isLandscape ? 20 : 18,
                          ),
                          height: 1.25,
                          color: AppColorsPalette.slate900,
                        ),
                      ),
                    ),
                  ],
                ),
                // Plan price
                Column(
                  crossAxisAlignment: .end,
                  mainAxisSize: .min,
                  children: [
                    Row(
                      children: [
                        FittedBox(
                          fit: .scaleDown,
                          child: Text(
                            // TODO: Update this data after
                            // Mock data
                            isAnnual ? '\$99.99' : '\$9.99',
                            style: AppTypography.semiBold.copyWith(
                              fontSize: context.lp(
                                20,
                                tablet: isLandscape ? 22 : 20,
                              ),
                              height: 1.4,
                              color: AppColorsPalette.slate900,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: .scaleDown,
                          child: Text(
                            isAnnual
                                ? context.l10n.premium_upgrade_year
                                : context.l10n.premium_upgrade_month,
                            style: AppTypography.regular.copyWith(
                              fontSize: context.lp(
                                14,
                                tablet: isLandscape ? 16 : 14,
                              ),
                              height: 20 / 14,
                              color: AppColorsPalette.gray850,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isAnnual)
                      FittedBox(
                        fit: .scaleDown,
                        child: Text(
                          // TODO: Update this data after
                          // Mock data
                          context.l10n.premium_upgrade_save(16),
                          style: AppTypography.semiBold.copyWith(
                            fontSize: context.lp(
                              12,
                              tablet: isLandscape ? 14 : 12,
                            ),
                            height: 16 / 12,
                            color: AppColorsPalette.cyan700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Badge Best Value
          if (isAnnual)
            Positioned(
              top: 2,
              right: 0,
              child: Container(
                padding: const .symmetric(horizontal: 8, vertical: 4),
                decoration: const BoxDecoration(
                  color: AppColorsPalette.blue800,
                  borderRadius: .only(
                    topRight: .circular(16),
                    bottomLeft: .circular(16),
                  ),
                ),
                child: FittedBox(
                  fit: .scaleDown,
                  child: Text(
                    context.l10n.premium_upgrade_best_value,
                    style: AppTypography.semiBold.copyWith(
                      fontSize: context.lp(
                        context.sp(12),
                        tablet: isLandscape ? 14 : 12,
                      ),
                      height: 16 / 12,
                      letterSpacing: 0.6,
                      color: AppColorsPalette.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
