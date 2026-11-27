import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SplashLogoSection extends StatelessWidget {
  const SplashLogoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        // White Squircle Icon Card
        Container(
          width: context.lp(100.w, tablet: 70.w),
          height: context.lp(100.w, tablet: 70.w),
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: .circular(24.r),
            boxShadow: [
              BoxShadow(
                color: AppColorsPalette.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              AssetConstant.icon.translate,
              width: context.lp(48.w, tablet: 32.w),
              height: context.lp(48.w, tablet: 32.w),
              color: AppColorsPalette.blue700,
              fit: .contain,
            ),
          ),
        ),
        SizedBox(height: context.lp(24.h, tablet: 16.h)),
        // Title
        Text(
          context.l10n.splash_app_title,
          style: AppTypography.bold.copyWith(
            color: AppColorsPalette.white,
            fontSize: context.lp(28, tablet: 36),
            height: 1.25,
          ),
          textAlign: .center,
        ),
        SizedBox(height: context.lp(8.h, tablet: 6.h)),
        // Subtitle
        Text(
          context.l10n.splash_app_subtitle,
          style: AppTypography.regular.copyWith(
            color: AppColorsPalette.white.withValues(alpha: 0.85),
            fontSize: context.lp(16, tablet: 18),
            height: 1.4,
          ),
          textAlign: .center,
        ),
      ],
    );
  }
}
