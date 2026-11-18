import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryHeaderSection extends StatelessWidget {
  const HistoryHeaderSection({super.key, this.onRecentPressed});

  final VoidCallback? onRecentPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      crossAxisAlignment: .center,
      children: [
        Text(
          context.l10n.history_title,
          style: AppTypography.bold.copyWith(
            fontSize: context.lp(24, tablet: 28),
            color: AppColorsPalette.slate900,
          ),
        ),
        InkWell(
          onTap: onRecentPressed,
          borderRadius: .circular(8),
          child: Padding(
            padding: context.edgeInsets(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: .min,
              children: [
                Image.asset(
                  AssetConstant.icon.recent,
                  width: 18,
                  height: 18,
                  fit: .contain,
                  color: AppColorsPalette.blue800,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.history_recent,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(14, tablet: 16),
                    color: AppColorsPalette.blue800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
