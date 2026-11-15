import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportActionButtons extends StatelessWidget {
  const ReportActionButtons({
    required this.onSubmit,
    required this.onCancel,
    this.isHorizontalLayout = false,
    this.isLoading = false,
    super.key,
  });
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final bool isHorizontalLayout;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isHorizontalLayout) {
      return Row(
        mainAxisAlignment: .center,
        children: [
          SizedBox(
            width: 180,
            child: CommonButton.filled(
              text: context.l10n.report_submit,
              onPressed: isLoading ? null : onSubmit,
              height: 56,
              cornerRadius: 16,
              backgroundColor: AppColorsPalette.blue700,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: CommonButton.outline(
              text: context.l10n.report_cancel,
              textStyle: const TextStyle(color: AppColorsPalette.gray600),
              onPressed: onCancel,
              height: 56,
              cornerRadius: 16,
              borderColor: AppColorsPalette.gray250,
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const .symmetric(horizontal: 40),
      child: Column(
        children: [
          CommonButton.filled(
            text: context.l10n.report_submit,
            onPressed: isLoading ? null : onSubmit,
            height: 48,
            cornerRadius: 16,
            backgroundColor: AppColorsPalette.blue700,
          ),
          const SizedBox(height: 12),
          CommonButton.outline(
            text: context.l10n.report_cancel,
            textStyle: const TextStyle(color: AppColorsPalette.gray600),
            onPressed: onCancel,
            height: 48,
            cornerRadius: 16,
            borderColor: AppColorsPalette.gray250,
          ),
        ],
      ),
    );
  }
}
