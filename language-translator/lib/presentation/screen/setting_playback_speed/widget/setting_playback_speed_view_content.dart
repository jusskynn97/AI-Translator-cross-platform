import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/setting_playback_speed_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/widget/playback_preview_panel.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/widget/playback_speed_selector.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingPlaybackSpeedViewContent extends StatelessWidget {
  const SettingPlaybackSpeedViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        onBackPressed: () =>
            context.read<SettingPlaybackSpeedNavigator>().goBack(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.edgeInsets(
            horizontal: context.lp(20, tablet: isLandscape ? 100 : 40),
            vertical: 24,
          ),
          child: Center(
            child: Column(
              spacing: 32,
              children: [
                const PlaybackSpeedSelector(),
                PlaybackPreviewPanel(
                  previewText: context.l10n.setting_preview_text,
                ),
                SizedBox(height: context.h(8)),
                const _BottomButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomButtons extends StatelessWidget {
  const _BottomButtons();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Column(
        spacing: 16,
        children: [
          CommonButton.filled(
            text: context.l10n.setting_save_speed,
            onPressed: () {
              // TODO: Handle save speed
            },
            cornerRadius: 16,
            width: .infinity,
          ),
          CommonButton.outline(
            text: context.l10n.back,
            onPressed: () {
              // TODO: Handle back
            },
            cornerRadius: 16,
            width: .infinity,
            borderColor: AppColorsPalette.gray250,
            textStyle: AppTypography.semiBold.copyWith(
              fontSize: 16,
              height: 20 / 16,
              color: AppColorsPalette.gray600,
            ),
          ),
        ],
      ),
    );
  }
}
