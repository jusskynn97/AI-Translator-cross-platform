// ignore_for_file: use_build_context_synchronously

import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/orbit_illustration.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/offline_support_badge.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class OnboardingFirst extends StatelessWidget {
  const OnboardingFirst({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    final double elementSpacing = 32;

    return Column(
      children: [
        // Skip button
        Align(
          alignment: .topRight,
          child: Padding(
            padding: const .only(right: 20),
            child: TextButton(
              onPressed: () async {
                await context
                    .read<OnboardingViewModel>()
                    .requestAllPermissions();
                context.read<GlobalViewModel>().completeOnboarding();
                context.read<OnboardingNavigator>().goToPremiumUpgrade();
              },
              child: Text(
                context.l10n.onboarding_skip,
                style: AppTypography.semiBold.copyWith(
                  fontSize: context.lp(16, tablet: 18),
                  color: AppColorsPalette.gray500,
                ),
              ),
            ),
          ),
        ),

        const Spacer(),

        // Content Container
        Padding(
          padding: const .symmetric(horizontal: 20),
          child: Column(
            children: [
              const OrbitIllustration(),

              SizedBox(height: context.h(elementSpacing)),

              // Title & Subtitle
              Text(
                context.l10n.onboarding_welcome,
                style: AppTypography.bold.copyWith(
                  fontSize: context.lp(28, tablet: 36),
                  letterSpacing: -0.56,
                  height: 1.2,
                ),
                textAlign: .center,
              ),
              SizedBox(height: context.lp(12, tablet: isLandscape ? 8 : 16)),
              Text(
                context.l10n.onboarding_introduce,
                style: AppTypography.regular.copyWith(
                  fontSize: context.lp(16, tablet: 18, smallMobile: 14),
                  color: AppColorsPalette.gray850,
                  height: 1.5,
                ),
                textAlign: .center,
              ),

              SizedBox(height: context.h(elementSpacing)),

              // Offline badge
              const OfflineSupportBadge(),
            ],
          ),
        ),

        const Spacer(),
      ],
    );
  }
}
