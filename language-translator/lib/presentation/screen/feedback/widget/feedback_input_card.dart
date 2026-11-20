import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';

class FeedbackInputCard extends StatelessWidget {
  const FeedbackInputCard({
    super.key,
    required this.label,
    required this.placeholder,
    this.onChanged,
    this.initialValue,
    this.minLines,
    this.maxLines,
    this.keyboardType,
    this.height,
  });

  final String label;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const .all(16),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: height != null ? .max : .min,
        children: [
          Text(
            label,
            style: AppTypography.semiBold.copyWith(
              fontSize: 12,
              letterSpacing: 0.6,
              color: AppColorsPalette.slate900,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            flex: height != null ? 1 : 0,
            child: TextFormField(
              initialValue: initialValue,
              onChanged: onChanged,
              minLines: minLines,
              maxLines: maxLines ?? (height != null ? null : 1),
              expands: height != null,
              keyboardType: keyboardType,
              textAlignVertical: .top,
              style: AppTypography.regular.copyWith(
                fontSize: 15,
                color: AppColorsPalette.lavender300,
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: .zero,
                hintText: placeholder,
                hintStyle: AppTypography.regular.copyWith(
                  fontSize: 16,
                  color: AppColorsPalette.gray400,
                  fontStyle: .italic,
                ),
                border: .none,
                focusedBorder: .none,
                enabledBorder: .none,
                errorBorder: .none,
                disabledBorder: .none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
