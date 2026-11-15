import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportTranslationHeader extends StatelessWidget {
  const ReportTranslationHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.report_description,
      style: AppTypography.regular.copyWith(
        fontSize: 14.0,
        color: AppColorsPalette.gray850,
        height: 1.4,
      ),
    );
  }
}
