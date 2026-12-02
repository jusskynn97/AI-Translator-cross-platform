import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ListeningTitle extends StatelessWidget {
  const ListeningTitle({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceViewModel, VoiceState, bool>(
      selector: (state) => state.actionStatus == .listening,
      builder: (context, isListening) {
        return AnimatedOpacity(
          opacity: isListening ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Padding(
              padding: .only(top: context.h(24)),
              child: !isListening
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        Text(
                          context.l10n.voice_listening,
                          style: AppTypography.bold.copyWith(
                            fontSize: context.lp(24, tablet: 28),
                            color: AppColorsPalette.slate900,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
