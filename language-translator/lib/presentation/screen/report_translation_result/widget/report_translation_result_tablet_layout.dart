import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_navigator.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_state.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_view_model.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_details_input.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_issue_selector.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_translation_card.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_translation_header.dart';

class ReportTranslationResultTabletLayout extends StatelessWidget {
  const ReportTranslationResultTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      ReportTranslationResultViewModel,
      ReportTranslationResultState
    >(
      builder: (context, state) {
        final viewModel = context.read<ReportTranslationResultViewModel>();
        final isLandscape = MediaQuery.of(context).orientation == .landscape;

        return Column(
          crossAxisAlignment: .start,
          children: [
            const ReportTranslationHeader(),
            const SizedBox(height: 32),
            ReportTranslationCard(
              originalText: state.originalText,
              translatedText: state.translatedText,
              sourceName: state.sourceName,
              isHorizontalLayout: true,
            ),
            const SizedBox(height: 32),
            if (isLandscape) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    Expanded(
                      child: ReportIssueSelector(
                        selectedIssue: state.selectedIssue,
                        onIssueSelected: viewModel.selectIssue,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Expanded(
                            child: ReportDetailsInput(
                              initialValue: state.additionalDetails,
                              onChanged: viewModel.updateAdditionalDetails,
                              expand: true,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ReportActionButtons(
                            isHorizontalLayout: true,
                            isLoading: state.isLoading,
                            onSubmit: viewModel.submitReport,
                            onCancel: context
                                .read<ReportTranslationResultNavigator>()
                                .pop,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .start,
                  children: [
                    Expanded(
                      child: ReportIssueSelector(
                        selectedIssue: state.selectedIssue,
                        onIssueSelected: viewModel.selectIssue,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: ReportDetailsInput(
                        initialValue: state.additionalDetails,
                        onChanged: viewModel.updateAdditionalDetails,
                        expand: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ReportActionButtons(
                isHorizontalLayout: false,
                isLoading: state.isLoading,
                onSubmit: viewModel.submitReport,
                onCancel: context.read<ReportTranslationResultNavigator>().pop,
              ),
              const SizedBox(height: 24),
            ],
          ],
        );
      },
    );
  }
}
