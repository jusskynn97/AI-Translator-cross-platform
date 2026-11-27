import 'package:ai_language_translator/presentation/screen/onboarding/widget/usage_card.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class OnboardingSecond extends StatelessWidget {
  const OnboardingSecond({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    final double gridSpacing = context.lp(16, tablet: isLandscape ? 12 : 24);

    return Padding(
      padding: .symmetric(horizontal: context.lp(20.w, tablet: 40.w)),
      child: Column(
        children: [
          const Spacer(),

          Text(
            context.l10n.onboarding_question,
            textAlign: .center,
            style: AppTypography.bold.copyWith(
              fontSize: context.lp(28, tablet: 36),
              letterSpacing: -0.56,
              height: 1.2,
            ),
          ),

          SizedBox(height: context.lp(16.h, tablet: isLandscape ? 8.h : 16.h)),

          Text(
            context.l10n.onboarding_personalize,
            textAlign: .center,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(16, tablet: 18, smallMobile: 14),
              color: AppColorsPalette.gray850,
            ),
          ),

          SizedBox(height: context.lp(32.h, tablet: isLandscape ? 32.h : 40.h)),

          // Grid 2x2
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isLandscape && context.isTablet ? 4 : 2,
            mainAxisSpacing: gridSpacing,
            crossAxisSpacing: gridSpacing,
            childAspectRatio: context.lp(1.0, tablet: isLandscape ? 1.3 : 1.6),
            children: [
              UsageCard(
                iconAsset: AssetConstant.icon.travel,
                label: context.l10n.onboarding_travel,
              ),
              UsageCard(
                iconAsset: AssetConstant.icon.business,
                label: context.l10n.onboarding_business,
              ),
              UsageCard(
                iconAsset: AssetConstant.icon.education,
                label: context.l10n.onboarding_education,
              ),
              UsageCard(
                iconAsset: AssetConstant.icon.dailyLife,
                label: context.l10n.onboarding_daily_life,
              ),
            ],
          ),

          const Spacer(),
        ],
      ),
    );
  }
}
