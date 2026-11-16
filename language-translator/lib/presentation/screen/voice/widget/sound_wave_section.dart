import 'package:ai_language_translator/presentation/animation/audio_wave_animation.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SoundWaveSection extends StatelessWidget {
  const SoundWaveSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, bool>(
      selector: (state) => state.actionStatus == .listening,
      builder: (context, isListening) {
        return Padding(
          padding: const .symmetric(vertical: 50.0),
          child: AnimatedOpacity(
            opacity: isListening ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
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
