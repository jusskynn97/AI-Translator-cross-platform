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

class ReportTranslationResultMobileLayout extends StatelessWidget {
  const ReportTranslationResultMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      ReportTranslationResultViewModel,
      ReportTranslationResultState
    >(
      builder: (context, state) {
        final viewModel = context.read<ReportTranslationResultViewModel>();

        return Column(
          crossAxisAlignment: .start,
          children: [
            const ReportTranslationHeader(),
            const SizedBox(height: 16),
            ReportTranslationCard(
              originalText: state.originalText,
              translatedText: state.translatedText,
              sourceName: state.sourceName,
              isHorizontalLayout: false,
            ),
            const SizedBox(height: 24),
            ReportIssueSelector(
              selectedIssue: state.selectedIssue,
              onIssueSelected: viewModel.selectIssue,
            ),
            const SizedBox(height: 24),
            ReportDetailsInput(
              initialValue: state.additionalDetails,
              onChanged: viewModel.updateAdditionalDetails,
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
        );
      },
    );
  }
}
