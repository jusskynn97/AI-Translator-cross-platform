import 'package:ai_language_translator/presentation/animation/audio_wave_animation.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceHeader extends StatelessWidget {
  const VoiceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 8,
      children: [_ListeningTitle(), ChangeLanguageBar(), _SoundWaveSection()],
    );
  }
}

class _ListeningTitle extends StatelessWidget {
  const _ListeningTitle();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, bool>(
      selector: (state) => state.isListening,
      builder: (context, isListening) {
        return AnimatedOpacity(
          opacity: isListening ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: SizedBox(
              height: isListening ? null : 0,
              child: Text(
                context.l10n.voice_listening,
                style: AppTypography.bold.copyWith(
                  fontSize: context.lp(24, tablet: 28),
                  color: AppColorsPalette.slate900,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SoundWaveSection extends StatelessWidget {
  const _SoundWaveSection();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, bool>(
      selector: (state) => state.isListening,
      builder: (context, isListening) {
        return Padding(
          padding: const .symmetric(vertical: 50.0),
          child: AnimatedOpacity(
            opacity: isListening ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            // TODO: Update sound wave base on voice input of user
            child: AudioWaveAnimation(
              width: context.w(200),
              heigh: context.lp(context.h(128), smallMobile: context.h(100)),
              isAnimating: isListening,
            ),
          ),
        );
      },
    );
  }
}
