import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class WordDetailCard extends StatelessWidget {
  const WordDetailCard({
    super.key,
    required this.title,
    required this.content,
    this.isLandscape = false,
  });

  final String title;
  final bool isLandscape;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.blue800.withValues(alpha: 0.5)),
      ),
      padding: const .all(12),
      width: .infinity,
      constraints: const BoxConstraints(minHeight: 126),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text.rich(
            TextSpan(
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(14, tablet: isLandscape ? 18 : 16),
                height: 24 / 14,
                color: AppColorsPalette.gray850,
              ),
              children: [
                TextSpan(text: title),
                TextSpan(
                  text: content,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(14, tablet: isLandscape ? 18 : 16),
                    height: 24 / 14,
                    color: AppColorsPalette.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
