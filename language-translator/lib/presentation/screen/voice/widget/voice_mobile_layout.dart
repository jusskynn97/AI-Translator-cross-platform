import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/recent_activity_section.dart';
import 'package:ai_language_translator/presentation/common/widget/translate_input_output_section.dart';
import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/listening_title.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/sound_wave_section.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_footer.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_transcript_panel.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceMobileLayout extends StatelessWidget {
  const VoiceMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ListeningTitle(),
        Expanded(
          child: Stack(
            clipBehavior: .none,
            children: [
              BlocSelector<VoiceViewModel, VoiceState, (ActionStatus, String)>(
                selector: (state) => (state.actionStatus, state.sourceText),
                builder: (context, data) {
                  final (actionStatus, sourceText) = data;
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: switch (actionStatus) {
                      .initial || .listening => _buildInitialListening(context),
                      .loading => _buildLoading(),
                      _ => _buildResult(context, sourceText: sourceText),
                    },
                  );
                },
              ),
              Align(
                alignment: .topCenter,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Material(
                      elevation: 4,
                      shadowColor: AppColorsPalette.black.withValues(
                        alpha: 0.15,
                      ),
                      borderRadius: .circular(9999),
                      child: const ChangeLanguageBar(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInitialListening(BuildContext context) {
    return SafeArea(
      key: const ValueKey('initial_listening'),
      bottom: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: context.edgeInsets(horizontal: 20, vertical: 24),
                child: const Column(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: .min,
                      children: [
                        _BarSpacer(),
                        SoundWaveSection(),
                        VoiceTranscriptPanel(),
                      ],
                    ),
                    VoiceFooter(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      key: ValueKey('loading'),
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildResult(BuildContext context, {required String sourceText}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: SafeArea(
              bottom: true,
              child: Padding(
                padding: const .symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const _BarSpacer(),
                    BlocSelector<
                      VoiceViewModel,
                      VoiceState,
                      ({String sourceText, String targetText, bool isEditing})
                    >(
                      selector: (state) => (
                        sourceText: state.sourceText,
                        targetText: state.targetText,
                        isEditing: state.actionStatus == .editing,
                      ),
                      builder: (context, data) {
                        return TranslateInputOutputSection(
                          sourceText: data.sourceText,
                          targetText: data.targetText,
                          isEditing: data.isEditing,
                          onTap: context.read<VoiceViewModel>().startEditing,
                          onChanged: context
                              .read<VoiceViewModel>()
                              .onSourceTextChanged,
                          onClear: context.read<VoiceViewModel>().clear,
                        );
                      },
                    ),

                    // If the source text is a single word, display detail cards
                    if (sourceText.isSingleWord) ...[
                      const SizedBox(height: 32),
                      _WordDetailCards(
                        sourceText: sourceText,
                        context: context,
                      ),
                    ],
                    const RecentActivitySection(isTablet: false),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Placeholder Have the same size with [ChangeLanguageBar] to push the content down
/// below the floating bar at the top.
class _BarSpacer extends StatelessWidget {
  const _BarSpacer();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: .topCenter,
      child: IgnorePointer(
        child: Opacity(
          opacity: 0,
          child: Column(children: [ChangeLanguageBar(), SizedBox(height: 32)]),
        ),
      ),
    );
  }
}

class _WordDetailCards extends StatelessWidget {
  const _WordDetailCards({required this.sourceText, required this.context});

  final String sourceText;
  final BuildContext context;

  @override
  Widget build(BuildContext ctx) {
    // TODO: Replace mock data with real data
    final cards = [
      WordDetailCard(
        title: context.l10n.title_definition_card,
        content: sourceText,
      ),
      WordDetailCard(
        title: context.l10n.title_example_card,
        content: sourceText,
      ),
      WordDetailCard(
        title: context.l10n.title_translation_card,
        content: sourceText,
      ),
    ];

    return Column(
      mainAxisSize: .min,
      children: [
        for (final card in cards) ...[card, SizedBox(height: ctx.h(12))],
      ],
    );
  }
}
