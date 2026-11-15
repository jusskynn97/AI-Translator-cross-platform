import 'package:ai_language_translator/utility/enumeration/report_issue_type.dart';
import 'package:ai_language_translator/utility/extension/report_issue_type.dart';
import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportIssueSelector extends StatelessWidget {
  const ReportIssueSelector({
    required this.selectedIssue,
    required this.onIssueSelected,
    super.key,
  });
  final ReportIssueType selectedIssue;
  final ValueChanged<ReportIssueType> onIssueSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          context.l10n.report_issue_title,
          style: AppTypography.bold.copyWith(
            fontSize: 16,
            color: AppColorsPalette.slate900,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: .circular(16),
            border: .all(color: AppColorsPalette.gray250),
          ),
          clipBehavior: .antiAlias,
          child: Column(
            children: List.generate(ReportIssueType.values.length, (index) {
              final issue = ReportIssueType.values[index];
              final isSelected = issue == selectedIssue;
              final isLast = index == ReportIssueType.values.length - 1;

              return Column(
                children: [
                  InkWell(
                    onTap: () => onIssueSelected(issue),
                    child: Padding(
                      padding: const .symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          _buildRadioButton(isSelected),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              issue.getLabel(context),
                              style: AppTypography.medium.copyWith(
                                fontSize: 14,
                                color: isSelected
                                    ? AppColorsPalette.slate900
                                    : AppColorsPalette.gray800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColorsPalette.gray100,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    if (isSelected) {
      return Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          shape: .circle,
          color: AppColorsPalette.blue700,
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: .circle,
              color: AppColorsPalette.white,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: .circle,
        border: .all(color: AppColorsPalette.gray300, width: 1.5),
      ),
    );
  }
}
