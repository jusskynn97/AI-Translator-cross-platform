import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/common/widget/translate_input_output_section.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/native_ad_widget.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/listening_title.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/sound_wave_section.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_footer.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_transcript_panel.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceMobileLayout extends StatelessWidget {
  const VoiceMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const NativeAdWidget(templateType: .small),
        const ListeningTitle(),
        const RSizedBox(height: 8),
        Material(
          elevation: 4,
          shadowColor: AppColorsPalette.black.withValues(alpha: 0.15),
          borderRadius: .circular(9999),
          child: const ChangeLanguageBar(),
        ),
        const RSizedBox(height: 32),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final voice = context.watch<VoiceViewModel>().state;
              final translation = context.watch<TranslationViewModel>();
              final state = translation.state;
              if (voice.isListening || voice.recognizedText.isEmpty) {
                return _buildInitialListening(context, constraints);
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                children: [
                  TranslateInputOutputSection(
                    sourceText: state.inputText,
                    targetText: state.targetText,
                    isEditing: state.actionStatus == .editing,
                    isLoading: state.actionStatus == .loading,
                    onTap: translation.editInputText,
                    onChanged: translation.onInputTextChanged,
                    onClear: () {
                      translation.clearInputText();
                      context.read<VoiceViewModel>().clearTranscript();
                    },
                  ),
                  if (state.translationResult?.onDevice == true)
                    const TranslationAttribution(),
                  if (state.errorMessage case final message?)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(message),
                    ),
                  const SizedBox(height: 24),
                  const VoiceFooter(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInitialListening(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    return SingleChildScrollView(
      key: const ValueKey('initial_listening'),
      physics: const ClampingScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Padding(
          padding: .only(
            left: 20,
            right: 20,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: const Column(
            mainAxisAlignment: .spaceBetween,
            children: [
              Column(
                mainAxisSize: .min,
                children: [SoundWaveSection(), VoiceTranscriptPanel()],
              ),
              VoiceFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
