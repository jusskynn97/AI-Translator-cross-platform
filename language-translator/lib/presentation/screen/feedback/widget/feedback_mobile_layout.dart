import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_input_card.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class FeedbackMobileLayout extends StatelessWidget {
  const FeedbackMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackViewModel, FeedbackState>(
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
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
              const SizedBox(height: 32),
              FeedbackInputCard(
                label: context.l10n.feedback_label_your_feedback,
                placeholder: context.l10n.feedback_hint_your_feedback,
                initialValue: state.feedbackText,
                onChanged: context.read<FeedbackViewModel>().updateFeedback,
                minLines: 8,
                maxLines: 12,
              ),
              const SizedBox(height: 16),
              FeedbackInputCard(
                label: context.l10n.feedback_label_email_optional,
                placeholder: context.l10n.feedback_hint_email_optional,
                initialValue: state.emailText,
                onChanged: context.read<FeedbackViewModel>().updateEmail,
                keyboardType: .emailAddress,
                minLines: 1,
                maxLines: 1,
              ),
              const SizedBox(height: 40),
              const FeedbackActionButtons(),
            ],
          ),
        );
      },
    );
  }
}
