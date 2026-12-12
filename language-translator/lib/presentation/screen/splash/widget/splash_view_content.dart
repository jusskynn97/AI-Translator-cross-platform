import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/animation/fade_scale_animation.dart';
import 'package:ai_language_translator/presentation/animation/linear_progress_animation.dart';
import 'package:ai_language_translator/presentation/screen/splash/splash_navigator.dart';
import 'package:ai_language_translator/presentation/screen/splash/widget/splash_logo_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SplashViewContent extends StatelessWidget {
  const SplashViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RepaintBoundary(
        child: Container(
          width: .infinity,
          height: .infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [AppColorsPalette.blue700, AppColorsPalette.blue850],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Center Logo & Title with Common Animation
                const Center(
                  child: FadeScaleAnimation(
                    duration: Duration(milliseconds: 1000),
                    child: SplashLogoSection(),
                  ),
                ),

                // Bottom Progress Bar with Common Animation
                Positioned(
                  bottom: context.lp(48.h, tablet: 40.h),
                  left: 0,
                  right: 0,
                  child: Center(
                    child: LinearProgressAnimation(
                      duration: const Duration(milliseconds: 2200),
                      width: context.lp(130.w, tablet: 80.w),
                      height: 4,
                      trackColor: AppColorsPalette.white.withValues(
                        alpha: 0.25,
                      ),
                      progressColor: AppColorsPalette.white,
                      onCompleted: () async {
                        final globalViewModel = context.read<GlobalViewModel>();
                        await globalViewModel.startupReady;
                        if (!context.mounted) return;
                        final globalState = globalViewModel.state;
                        final splashNavigator = context.read<SplashNavigator>();

                        if (!globalState.isOnboardingCompleted) {
                          splashNavigator.goToOnboarding();
                        } else {
                          splashNavigator.goToHome();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
