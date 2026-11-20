import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/feedback/feedback_navigator.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class FeedbackActionButtons extends StatelessWidget {
  const FeedbackActionButtons({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackViewModel, FeedbackState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: .min,
          children: [
            CommonButton.filled(
              text: context.l10n.feedback_button_send,
              onPressed: (state.canSubmit && !state.isLoading)
                  ? () => context.read<FeedbackViewModel>().submitFeedback()
                  : null,
              backgroundColor: AppColorsPalette.blue600,
              disabledBackgroundColor: AppColorsPalette.blue400.withValues(
                alpha: 0.5,
              ),
              disabledTextColor: AppColorsPalette.white,
              cornerRadius: 16,
              height: 54,
            ),
            const SizedBox(height: 12),
            CommonButton.outline(
              text: context.l10n.feedback_button_cancel,
              onPressed: () => context.read<FeedbackNavigator>().goToBack(),
              borderColor: AppColorsPalette.gray250,
              borderWidth: 1,
              textStyle: AppTypography.bold.copyWith(
                color: AppColorsPalette.gray700,
              ),
              cornerRadius: 16,
              height: 54,
            ),
          ],
        );
      },
    );
  }
}
