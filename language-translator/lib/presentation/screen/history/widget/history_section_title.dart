import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class HistorySectionTitle extends StatelessWidget {
  const HistorySectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: AppTypography.semiBold.copyWith(
        fontSize: context.lp(12, tablet: 14),
        letterSpacing: 1.2,
        color: AppColorsPalette.gray600,
      ),
    );
  }
}
