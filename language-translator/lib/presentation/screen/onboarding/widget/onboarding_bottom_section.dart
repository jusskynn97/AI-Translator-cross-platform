// ignore_for_file: use_build_context_synchronously
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/page_indicator.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class OnboardingBottomSection extends StatelessWidget {
  const OnboardingBottomSection({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.pageController,
  });

  final int currentPage;
  final int pageCount;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    final isLastPage = currentPage == pageCount - 1;

    return Padding(
      padding: .symmetric(
        horizontal: context.lp(20.w, tablet: 40.w),
        vertical: context.lp(24.h, tablet: isLandscape ? 24.h : 40.h),
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          PageIndicator(currentPage: currentPage, pageCount: pageCount),
          SizedBox(height: context.lp(32.h, tablet: isLandscape ? 24.h : 32.h)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: CommonButton.filled(
              key: ValueKey<bool>(isLastPage),
              text: isLastPage
                  ? context.l10n.onboarding_start_translating
                  : context.l10n.onboarding_continue,
              trailingIcon: isLastPage
                  ? Padding(
                      padding: const .only(right: 16),
                      child: Image.asset(
                        AssetConstant.icon.rightArrow,
                        height: context.h(16),
                        fit: .contain,
                      ),
                    )
                  : null,
              cornerRadius: 16,
              onPressed: () => _handleNextPage(context),
            ),
          ),
        ],
      ),
    );
  }

  void _handleNextPage(BuildContext context) async {
    final isLastPage = currentPage == pageCount - 1;
    if (!isLastPage) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      await context.read<OnboardingViewModel>().requestAllPermissions();
      context.read<GlobalViewModel>().completeOnboarding();
      context.read<OnboardingNavigator>().goToPremiumUpgrade();
    }
  }
}
