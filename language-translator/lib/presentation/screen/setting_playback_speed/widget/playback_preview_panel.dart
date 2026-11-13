import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PlaybackPreviewPanel extends StatelessWidget {
  const PlaybackPreviewPanel({
    super.key,
    required this.onPlayPreview,
    this.previewText = '"This is how translated speech will sound."',
  });

  final VoidCallback onPlayPreview;
  final String previewText;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      width: .infinity,
      padding: context.edgeInsets(all: 24),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(24),
        border: .all(width: 1, color: AppColorsPalette.gray250),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: AppColorsPalette.black.withValues(alpha: 0.04),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          Text(
            'PREVIEW',
            style: AppTypography.semiBold.copyWith(
              fontSize: context.lp(14, tablet: 16),
              letterSpacing: 1.2,
              height: 20 / 14,
              color: AppColorsPalette.gray500,
            ),
          ),
          Text(
            previewText,
            style: AppTypography.semiBold.copyWith(
              fontSize: context.lp(20, tablet: 24, smallMobile: 18),
              height: 30 / 20,
              color: AppColorsPalette.slate900,
            ),
          ),
          SizedBox(height: context.h(8)),
          Center(
            child: CommonButton.filled(
              text: 'Play preview',
              leadingIcon: Image.asset(
                AssetConstant.icon.startButtonWhite,
                width: context.w(24),
                height: context.h(24),
                fit: .contain,
              ),
              iconSpacingFromText: 12,
              cornerRadius: 999,
              onPressed: onPlayPreview,
              padding: const .symmetric(horizontal: 36, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
