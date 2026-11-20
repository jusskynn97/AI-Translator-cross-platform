import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_input_card.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class FeedbackTabletLayout extends StatelessWidget {
  const FeedbackTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return BlocBuilder<FeedbackViewModel, FeedbackState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              context.l10n.feedback_subtitle,
              style: AppTypography.regular.copyWith(
                fontSize: 16,
                color: AppColorsPalette.gray850,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            if (isLandscape)
              _buildLandscapeFields(
                context,
                context.read<FeedbackViewModel>(),
                state,
              )
            else
              _buildPortraitFields(
                context,
                context.read<FeedbackViewModel>(),
                state,
              ),
            const SizedBox(height: 36),
            Padding(
              padding: isLandscape ? const .symmetric(horizontal: 150) : .zero,
              child: const FeedbackActionButtons(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLandscapeFields(
    BuildContext context,
    FeedbackViewModel viewModel,
    FeedbackState state,
  ) {
    return Row(
      crossAxisAlignment: .start,
      children: [
        Expanded(
          child: FeedbackInputCard(
            height: 260,
            label: context.l10n.feedback_label_your_feedback,
            placeholder: context.l10n.feedback_hint_your_feedback,
            initialValue: state.feedbackText,
            onChanged: viewModel.updateFeedback,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: FeedbackInputCard(
            height: 260,
            label: context.l10n.feedback_label_email_optional,
            placeholder: context.l10n.feedback_hint_email_optional,
            initialValue: state.emailText,
            onChanged: viewModel.updateEmail,
            keyboardType: .emailAddress,
          ),
        ),
      ],
    );
  }

  Widget _buildPortraitFields(
    BuildContext context,
    FeedbackViewModel viewModel,
    FeedbackState state,
  ) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        FeedbackInputCard(
          label: context.l10n.feedback_label_your_feedback,
          placeholder: context.l10n.feedback_hint_your_feedback,
          initialValue: state.feedbackText,
          onChanged: viewModel.updateFeedback,
          minLines: 10,
          maxLines: 14,
        ),
        const SizedBox(height: 20),
        FeedbackInputCard(
          label: context.l10n.feedback_label_email_optional,
          placeholder: context.l10n.feedback_hint_email_optional,
          initialValue: state.emailText,
          onChanged: viewModel.updateEmail,
          keyboardType: .emailAddress,
          minLines: 1,
          maxLines: 1,
        ),
      ],
    );
  }
}
