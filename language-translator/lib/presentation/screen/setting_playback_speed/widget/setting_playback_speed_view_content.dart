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

class SettingPlaybackSpeedViewContent extends StatefulWidget {
  const SettingPlaybackSpeedViewContent({super.key});

  @override
  State<SettingPlaybackSpeedViewContent> createState() =>
      _SettingPlaybackSpeedViewContentState();
}

class _SettingPlaybackSpeedViewContentState
    extends State<SettingPlaybackSpeedViewContent> {
  double _selectedSpeed = 1.0;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Scaffold(
      backgroundColor: AppColorsPalette.gray50,
      appBar: CommonAppBar(
        title: 'Playback speed',
        onBackPressed: () => context.read<SettingPlaybackSpeedNavigator>().goBack(),
      ),
      body: SafeArea(
        bottom: true,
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
                PlaybackSpeedSelector(
                  selectedSpeed: _selectedSpeed,
                  onSpeedSelected: (speed) {
                    setState(() => _selectedSpeed = speed);
                  },
                ),
                PlaybackPreviewPanel(
                  onPlayPreview: () {},
                ),
                SizedBox(height: context.h(8)),
                _buildBottomButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Column(
        spacing: 16,
        children: [
          CommonButton.filled(
            text: 'Save speed',
            onPressed: () {},
            cornerRadius: 24,
            height: 72,
            width: .infinity,
          ),
          CommonButton.outline(
            text: 'Back',
            onPressed: () => context.read<SettingPlaybackSpeedNavigator>().goBack(),
            cornerRadius: 24,
            height: 72,
            width: .infinity,
            borderColor: AppColorsPalette.gray300,
            textStyle: AppTypography.semiBold.copyWith(
              color: AppColorsPalette.gray700,
            ),
          ),
        ],
      ),
    );
  }
}
