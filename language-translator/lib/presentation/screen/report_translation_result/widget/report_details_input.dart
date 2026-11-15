import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportDetailsInput extends StatelessWidget {
  const ReportDetailsInput({
    required this.initialValue,
    required this.onChanged,
    this.expand = false,
    super.key,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final input = Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250),
      ),
      padding: const .symmetric(horizontal: 16, vertical: 12),
      child: TextFormField(
        initialValue: initialValue,
        onChanged: onChanged,
        expands: expand,
        minLines: expand ? null : 6,
        maxLines: expand ? null : 10,
        scrollPadding: const .only(bottom: 140),
        style: AppTypography.regular.copyWith(
          fontSize: 14,
          color: AppColorsPalette.lavender300,
        ),
        decoration: InputDecoration(
          hintText: context.l10n.report_details_hint,
          hintStyle: AppTypography.regular.copyWith(
            fontSize: 14,
            fontStyle: .italic,
            color: AppColorsPalette.gray400,
          ),
          isDense: true,
          contentPadding: .zero,
          border: .none,
          enabledBorder: .none,
          focusedBorder: .none,
        ),
      ),
    );

    if (expand) {
      return Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            context.l10n.report_details_title,
            style: AppTypography.bold.copyWith(
              fontSize: 16,
              color: AppColorsPalette.slate900,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: input),
        ],
      );
    }

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          context.l10n.report_details_title,
          style: AppTypography.bold.copyWith(
            fontSize: 16,
            color: AppColorsPalette.slate900,
          ),
        ),
        const SizedBox(height: 12),
        input,
      ],
    );
  }
}
