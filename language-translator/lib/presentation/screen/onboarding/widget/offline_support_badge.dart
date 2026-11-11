import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class OfflineSupportBadge extends StatelessWidget {
  const OfflineSupportBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(context.r(20)),
        border: .all(color: AppColorsPalette.gray250),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              color: AppColorsPalette.blue800,
              shape: .circle,
            ),
            child: Center(
              child: Image.asset(
                AssetConstant.icon.tickWhite,
                width: context.w(9),
                height: context.h(7),
                fit: .contain,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.onboarding_offline_support,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(12),
              color: AppColorsPalette.gray850,
            ),
          ),
        ],
      ),
    );
  }
}
