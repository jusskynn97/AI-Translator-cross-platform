import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportTranslationCard extends StatelessWidget {
  const ReportTranslationCard({
    required this.originalText,
    required this.translatedText,
    required this.sourceName,
    this.isHorizontalLayout = false,
    super.key,
  });
  final String originalText;
  final String translatedText;
  final String sourceName;
  final bool isHorizontalLayout;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250),
      ),
      padding: .all(context.lp(16.0, tablet: 20.0)),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (isHorizontalLayout)
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(child: _buildOriginalSection(context)),
                const SizedBox(width: 16),
                Expanded(child: _buildTranslatedSection(context)),
              ],
            )
          else ...[
            _buildOriginalSection(context),
            const SizedBox(height: 16),
            _buildTranslatedSection(context),
          ],
        ],
      ),
    );
  }

  Widget _buildOriginalSection(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          context.l10n.report_original_text_title,
          style: AppTypography.semiBold.copyWith(
            fontSize: 10,
            letterSpacing: 1,
            color: AppColorsPalette.gray500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: .infinity,
          padding: const .all(14),
          decoration: BoxDecoration(
            color: AppColorsPalette.gray100,
            borderRadius: .circular(12),
          ),
          child: Text(
            originalText,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              height: 1.4,
              color: AppColorsPalette.slate700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTranslatedSection(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          context.l10n.report_translated_text_title,
          style: AppTypography.semiBold.copyWith(
            fontSize: 10,
            letterSpacing: 1,
            color: AppColorsPalette.gray850,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: .infinity,
          padding: const .all(14),
          decoration: BoxDecoration(
            color: AppColorsPalette.blue50,
            borderRadius: .circular(12),
          ),
          child: Text(
            translatedText,
            style: AppTypography.medium.copyWith(
              fontSize: 14,
              height: 1.4,
              color: AppColorsPalette.blue900,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.report_source_prefix(sourceName),
          style: AppTypography.regular.copyWith(
            fontSize: 12,
            fontStyle: .italic,
            color: AppColorsPalette.gray400,
          ),
        ),
      ],
    );
  }
}
