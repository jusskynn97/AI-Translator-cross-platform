import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class UsageCard extends StatelessWidget {
  const UsageCard({super.key, required this.iconAsset, required this.label});

  final String iconAsset;
  final String label;

  @override
  Widget build(BuildContext context) {
    final double iconBgSize = context.lp(48, tablet: 56);
    final double iconSize = context.lp(23, tablet: 28);
    final double spacing = context.lp(12, tablet: 16);
    final double fontSize = context.lp(16, tablet: 18);

    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Container(
            width: context.w(iconBgSize),
            height: context.h(iconBgSize),
            decoration: const BoxDecoration(
              color: AppColorsPalette.lavender50,
              shape: .circle,
            ),
            child: Center(
              child: Image.asset(
                iconAsset,
                height: context.h(iconSize),
                fit: .contain,
              ),
            ),
          ),
          SizedBox(height: context.h(spacing)),

          Text(
            label,
            style: AppTypography.semiBold.copyWith(
              fontSize: fontSize,
              color: AppColorsPalette.slate900,
            ),
          ),
        ],
      ),
    );
  }
}
