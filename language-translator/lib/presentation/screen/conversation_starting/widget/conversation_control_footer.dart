import 'package:ai_language_translator/presentation/screen/conversation_starting/conversation_starting_navigator.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ConversationControlFooter extends StatelessWidget {
  const ConversationControlFooter({
    super.key,
    required this.leftLanguage,
    required this.rightLanguage,
    required this.active,
    this.onLeft,
    this.onRight,
    this.onPause,
    this.onMic,
  });

  final String leftLanguage, rightLanguage;
  final bool active;
  final VoidCallback? onLeft, onRight, onPause, onMic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      decoration: BoxDecoration(
        border: .fromLTRB(
          top: const BorderSide(width: 1, color: AppColorsPalette.gray250),
        ),
        borderRadius: const .only(
          topLeft: .circular(36),
          topRight: .circular(36),
        ),
      ),
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: context.edgeInsets(top: 16),
          child: Column(
            mainAxisSize: .min,
            children: [
              const SizedBox(height: 16),
              _buildHintText(context),
              const SizedBox(height: 16),
              _buildControlBar(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the hint text displayed above the control bar.
  Widget _buildHintText(BuildContext context) {
    return Text(
      active
          ? 'Tap stop to finish your turn.'
          : 'Tap a speaker to start. Online audio is sent for transcription.',
      textAlign: .center,
      style: AppTypography.regular.copyWith(
        fontSize: 12,
        height: 16 / 12,
        color: AppColorsPalette.gray600,
      ),
    );
  }

  /// Builds the control bar containing speaker labels, pause button, mic button, and cancel button.
  Widget _buildControlBar(BuildContext context) {
    return Padding(
      padding: const .only(bottom: 24.0),
      child: Row(
        children: [
          Expanded(child: _buildSpeakerLabel(context, isSpeakerA: true)),
          const SizedBox(width: 8),
          _buildIconButton(
            context,
            iconAsset: AssetConstant.icon.pause,
            onTap: onPause,
          ),
          const SizedBox(width: 12),
          _buildMicButton(context),
          const SizedBox(width: 12),

          _buildIconButton(
            context,
            iconAsset: AssetConstant.icon.cancelBlue,
            onTap: () {
              context.read<ConversationStartingNavigator>().goBack();
            },
          ),
          const SizedBox(width: 8),
          Expanded(child: _buildSpeakerLabel(context, isSpeakerA: false)),
        ],
      ),
    );
  }

  /// Builds the speaker label widget displaying the speaker's name and language.
  Widget _buildSpeakerLabel(BuildContext context, {required bool isSpeakerA}) {
    return InkWell(
      onTap: isSpeakerA ? onLeft : onRight,
      child: Column(
        crossAxisAlignment: .center,
        mainAxisSize: .min,
        spacing: 4,
        children: [
          Text(
            isSpeakerA ? context.l10n.speaker_a : context.l10n.speaker_b,
            style: AppTypography.medium.copyWith(
              fontSize: context.lp(12, tablet: 14),
              letterSpacing: 0.4,
              height: 16 / 12,
              color: AppColorsPalette.gray600,
            ),
            overflow: .ellipsis,
          ),
          Text(
            isSpeakerA ? leftLanguage : rightLanguage,
            style: AppTypography.semiBold.copyWith(
              fontSize: context.lp(16, tablet: 18, smallMobile: 14),
              height: 24 / 16,
              color: AppColorsPalette.slate900,
            ),
            overflow: .ellipsis,
          ),
        ],
      ),
    );
  }

  /// Builds an icon button with the specified icon asset and tap callback.
  Widget _buildIconButton(
    BuildContext context, {
    required String iconAsset,
    required VoidCallback? onTap,
  }) {
    return CommonButton.outline(
      onPressed: onTap,
      width: 40,
      height: 40,
      cornerRadius: 9999,
      borderColor: AppColorsPalette.lavender300,
      borderWidth: 0.5,
      backgroundColor: AppColorsPalette.lavender50,
      padding: .zero,
      leadingIcon: Image.asset(iconAsset, width: 20, height: 20, fit: .contain),
    );
  }

  /// Builds the microphone button used for voice input.
  Widget _buildMicButton(BuildContext context) {
    return Material(
      color: AppColorsPalette.transparent,
      shape: const CircleBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onMic,
        highlightColor: AppColorsPalette.white.withValues(alpha: 0.4),
        splashColor: AppColorsPalette.white.withValues(alpha: 0.2),
        child: Ink(
          decoration: BoxDecoration(
            shape: .circle,
            color: AppColorsPalette.white.withValues(alpha: 0.98),
            gradient: const LinearGradient(
              begin: .topLeft,
              end: .bottomRight,
              colors: [AppColorsPalette.indigo700, AppColorsPalette.blue500],
            ),
          ),
          width: context.r(60),
          height: context.r(60),
          child: Padding(
            padding: const .all(14),
            child: active
                ? const Icon(Icons.stop_rounded, color: Colors.white)
                : Image.asset(AssetConstant.icon.micWhite),
          ),
        ),
      ),
    );
  }
}
