import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/presentation/animation/ripple_animation.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceFooter extends StatelessWidget {
  const VoiceFooter({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, (ActionStatus, bool)>(
      selector: (state) => (state.actionStatus, state.isTranscribing),
      builder: (context, data) {
        final (status, transcribing) = data;
        final active = status != .initial;
        final label = switch (data) {
          (_, true) => 'Cancel transcription',
          (.loading, _) => 'Cancel starting',
          (.listening, _) => context.l10n.voice_finish,
          _ => context.l10n.voice_start,
        };
        return Column(
          children: [
            // Ripple animation around the voice button when listening, otherwise just the button
            if (status == .listening)
              RippleAnimation(
                repeat: true,
                maxRadius: 100,
                duration: const Duration(seconds: 6),
                delay: const Duration(milliseconds: 300),
                ripplesCount: 3,
                color: AppColorsPalette.blue700,
                child: VoiceButton(isListening: active),
              )
            else
              VoiceButton(isListening: active),

            SizedBox(height: context.h(40)),

            // Text indicating the current state
            InkWell(
              onTap: () => VoiceButton.toggle(context),
              borderRadius: .circular(9999),
              child: Container(
                width: context.lp(150, tablet: 200, smallMobile: 120),
                height: context.lp(40, tablet: 48, smallMobile: 36),
                alignment: .center,
                decoration: BoxDecoration(
                  borderRadius: .circular(9999),
                  color: AppColorsPalette.white,
                  border: .all(color: AppColorsPalette.gray250, width: 1),
                  boxShadow: [
                    BoxShadow(
                      offset: const Offset(0, 1),
                      blurRadius: 2,
                      color: AppColorsPalette.black.withValues(alpha: 0.05),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    label,
                    key: ValueKey(label),
                    textAlign: .center,
                    style: AppTypography.medium.copyWith(
                      fontSize: context.lp(16, tablet: 18, smallMobile: 14),
                      height: 24 / 16,
                      color: AppColorsPalette.slate900,
                    ),
                  ),
                ),
              ),
            ),
            if (transcribing) ...[
              const SizedBox(height: 12),
              const Text('Transcribing recording…'),
            ],
            if (status == .initial) ...[
              const SizedBox(height: 12),
              const Text(
                'Online audio is sent for transcription.',
                textAlign: .center,
              ),
            ],
          ],
        );
      },
    );
  }
}
