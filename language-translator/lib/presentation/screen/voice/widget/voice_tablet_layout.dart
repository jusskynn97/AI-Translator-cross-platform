// import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
// import 'package:ai_language_translator/presentation/common/widget/recent_activity_section.dart';
// import 'package:ai_language_translator/presentation/common/widget/translate_input_output_section.dart';
// import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
// import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
// import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/listening_title.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/sound_wave_section.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_footer.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_transcript_panel.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
// import 'package:ai_language_translator/utility/enumeration/action_status.dart';
// import 'package:ai_language_translator/utility/extension/build_context.dart';
// import 'package:ai_language_translator/utility/extension/string.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceTabletLayout extends StatelessWidget {
  const VoiceTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    // final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Column(
      children: [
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
              // Comming soon
              return _buildInitialListening(context, constraints);

              /*
              return BlocSelector<VoiceViewModel, VoiceState, bool>(
                selector: (state) => state.isListening,
                builder: (context, isListening) {
                  return BlocSelector<
                    TranslationViewModel,
                    TranslationState,
                    (ActionStatus, String, String)
                  >(
                    selector: (state) =>
                        (state.actionStatus, state.inputText, state.targetText),
                    builder: (context, data) {
                      final (actionStatus, inputText, targetText) = data;
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: switch ((isListening, actionStatus)) {
                          (true, _) || (_, .initial) => _buildInitialListening(
                            context,
                            constraints,
                          ),
                          (false, _) => _buildResult(
                            context,
                            constraints: constraints,
                            inputText: inputText,
                            targetText: targetText,
                            actionStatus: actionStatus,
                            isLandscape: isLandscape,
                          ),
                        },
                      );
                    },
                  );
                },
              );
              */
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
              SizedBox(height: 16),
              VoiceFooter(),
            ],
          ),
        ),
      ),
    );
  }

  /*
  Widget _buildResult(
    BuildContext context, {
    required BoxConstraints constraints,
    required String inputText,
    required String targetText,
    required ActionStatus actionStatus,
    required bool isLandscape,
  }) {
    final translationViewModel = context.read<TranslationViewModel>();

    return SingleChildScrollView(
      key: const ValueKey('voice_result'),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Padding(
          padding: .only(
            left: 20,
            right: 20,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: Column(
            children: [
              TranslateInputOutputSection(
                sourceText: inputText,
                targetText: targetText,
                isEditing: actionStatus == .editing,
                isLoading: actionStatus == .loading,
                isLandscape: isLandscape,
                onTap: translationViewModel.editInputText,
                onChanged: translationViewModel.onInputTextChanged,
                onClear: translationViewModel.clearInputText,
              ),

              // If the source text is a single word, display detail cards
              if (inputText.isSingleWord) ...[
                const SizedBox(height: 32),
                _TabletWordDetailCards(
                  sourceText: inputText,
                  isLandscape: isLandscape,
                  context: context,
                ),
              ],
              const SizedBox(height: 16),
              const RecentActivitySection(isTablet: true),
            ],
          ),
        ),
      ),
    );
  }
  */
}

/*
class _TabletWordDetailCards extends StatelessWidget {
  const _TabletWordDetailCards({
    required this.sourceText,
    required this.isLandscape,
    required this.context,
  });

  final String sourceText;
  final bool isLandscape;
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    // TODO: Replace mock data with real data
    final cards = [
      WordDetailCard(
        title: context.l10n.title_definition_card,
        content: sourceText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.title_example_card,
        content: sourceText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.title_translation_card,
        content: sourceText,
        isLandscape: isLandscape,
      ),
    ];

    return Row(
      crossAxisAlignment: .start,
      children: [
        for (final card in cards) ...[
          Expanded(child: card),
          if (card != cards.last) const SizedBox(width: 16),
        ],
      ],
    );
  }
}
*/
