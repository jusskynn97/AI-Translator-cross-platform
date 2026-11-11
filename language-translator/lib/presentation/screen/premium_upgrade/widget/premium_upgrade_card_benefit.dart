import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradeCardBenefit extends StatelessWidget {
  const PremiumUpgradeCardBenefit({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      padding: context.edgeInsets(
        horizontal: context.lp(20, tablet: 12),
        vertical: 24,
      ),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColorsPalette.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        spacing: 24,
        children: [
          _contentBenefit(
            context: context,
            titleBenefit: context.l10n.premium_upgrade_remove_ads,
          ),
          const Divider(color: AppColorsPalette.gray250, height: 1),
          _contentBenefit(
            context: context,
            titleBenefit: context.l10n.premium_upgrade_unlock_document,
            decsription:
                context.l10n.premium_upgrade_unlock_document_description,
          ),
          const Divider(color: AppColorsPalette.gray250, height: 1),
          _contentBenefit(
            context: context,
            titleBenefit: context.l10n.premium_upgrade_unlock_real_time,
            decsription:
                context.l10n.premium_upgrade_unlock_real_time_description,
          ),
        ],
      ),
    );
  }

  Widget _iconTick({required BuildContext context}) {
    return SizedBox(
      width: context.lp(
        context.w(24),
        tablet: isLandscape ? context.w(16) : context.w(20),
      ),
      height: context.lp(
        context.h(24),
        tablet: isLandscape ? context.h(16) : context.h(20),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColorsPalette.lavender50,
          shape: .circle,
          border: .all(
            color: AppColorsPalette.gray250.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Center(
          child: Image.asset(
            AssetConstant.icon.tickBlueRound,
            width: context.lp(
              context.w(14),
              tablet: isLandscape ? context.w(6) : context.w(10),
            ),
            fit: .cover,
          ),
        ),
      ),
    );
  }

  Widget _contentBenefit({
    required BuildContext context,
    required String titleBenefit,
    String? decsription,
  }) {
    return Row(
      crossAxisAlignment: .start,
      spacing: 16,
      children: [
        SizedBox(
          height: isLandscape ? context.h(28) : context.h(24),
          child: _iconTick(context: context),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              FittedBox(
                fit: .scaleDown,
                child: Text(
                  titleBenefit,
                  style: AppTypography.medium.copyWith(
                    fontSize: context.lp(
                      context.sp(16),
                      tablet: isLandscape ? context.sp(8) : context.sp(10),
                    ),
                    height: 1.5,
                    color: AppColorsPalette.slate900,
                  ),
                ),
              ),
              if (decsription != null)
                Text(
                  decsription,
                  style: AppTypography.regular.copyWith(
                    fontSize: context.lp(
                      context.sp(14),
                      tablet: isLandscape ? context.sp(6) : context.sp(8),
                    ),
                    height: 20 / 14,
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
