import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceTranscriptPanel extends StatelessWidget {
  const VoiceTranscriptPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, bool>(
      selector: (state) => state.actionStatus == .listening,
      builder: (context, isListening) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: .circular(16),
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
          width: .infinity,
          constraints: .new(
            minHeight: isListening ? context.h(70) : context.h(100),
          ),
          child: Padding(
            padding: context.edgeInsets(all: 16.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: isListening
                  ? const _ListeningContent(key: ValueKey('listening'))
                  : const _IdleContent(key: ValueKey('idle')),
            ),
          ),
        );
      },
    );
  }
}

/// Static content displayed when the voice input is idle (not listening)
class _IdleContent extends StatelessWidget {
  const _IdleContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      spacing: 16,
      children: [
        Row(
          spacing: 8,
          mainAxisAlignment: context.lp(.start, tablet: .center),
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColorsPalette.blue800,
                shape: .circle,
              ),
            ),
            Text(
              context.l10n.voice_ready,
              style: AppTypography.semiBold.copyWith(
                fontSize: context.lp(12, tablet: 16),
                letterSpacing: 0.6,
                height: 16 / 12,
                color: AppColorsPalette.slate900,
              ),
            ),
          ],
        ),
        Padding(
          padding: const .symmetric(horizontal: 26),
          child: Text(
            context.l10n.voice_description,
            textAlign: .center,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(16, tablet: 20, smallMobile: 14),
              height: 24 / 16,
              fontStyle: .italic,
              color: AppColorsPalette.gray850,
            ),
          ),
        ),
      ],
    );
  }
}

/// Content displayed when the voice input is actively listening for user speech
class _ListeningContent extends StatelessWidget {
  const _ListeningContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, String>(
      selector: (state) => state.recognizedText,
      builder: (context, recognizedText) {
        final hasText = recognizedText.trim().isNotEmpty;
        return Padding(
          padding: const .symmetric(horizontal: 10),
          child: Text(
            hasText ? '"$recognizedText"' : context.l10n.voice_listening,
            textAlign: .center,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(16, tablet: 20, smallMobile: 14),
              height: 24 / 16,
              fontStyle: hasText ? .normal : .italic,
              color: hasText
                  ? AppColorsPalette.slate900
                  : AppColorsPalette.gray850,
            ),
          ),
        );
      },
    );
  }
}
