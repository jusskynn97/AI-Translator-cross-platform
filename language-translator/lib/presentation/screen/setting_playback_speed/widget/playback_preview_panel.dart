import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PlaybackPreviewPanel extends StatelessWidget {
  const PlaybackPreviewPanel({super.key});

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
            context.l10n.setting_preview,
            style: AppTypography.semiBold.copyWith(
              fontSize: 12,
              letterSpacing: 1.2,
              height: 20 / 12,
              color: AppColorsPalette.gray600,
            ),
          ),
          Text(
            context.l10n.setting_preview_text,
            style: AppTypography.regular.copyWith(
              fontSize: 16,
              height: 26 / 16,
              color: AppColorsPalette.slate900,
            ),
          ),
          Center(
            child: CommonButton.filled(
              text: context.l10n.setting_play_preview,
              leadingIcon: Image.asset(
                AssetConstant.icon.startButtonWhite,
                width: 16,
                fit: .contain,
              ),
              iconSpacingFromText: 12,
              cornerRadius: 9999,
              onPressed: () {
                context.read<SettingPlaybackSpeedViewModel>().previewSpeed();
              },
              padding: const .symmetric(horizontal: 36, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
