import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/document_file.dart';
import 'package:flutter/material.dart';

class DocumentPreviewHeaderSection extends StatelessWidget {
  const DocumentPreviewHeaderSection({
    super.key,
    required this.file,
    this.currentPage = 0,
    this.totalPages = 0,
  });

  final DocumentFile file;
  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      padding: const .symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColorsPalette.white,
        border: Border(
          bottom: BorderSide(color: AppColorsPalette.gray250, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const .symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColorsPalette.lavender50,
              borderRadius: .circular(6),
              border: .all(color: AppColorsPalette.lavender100),
            ),
            child: Text(
              file.normalizedExtension.toUpperCase(),
              style: AppTypography.bold.copyWith(
                fontSize: 11,
                color: AppColorsPalette.blue700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              file.formattedSize,
              style: AppTypography.medium.copyWith(
                fontSize: 13,
                color: AppColorsPalette.gray600,
              ),
            ),
          ),
          if (file.isPdf && totalPages > 0)
            Container(
              padding: const .symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColorsPalette.gray200,
                borderRadius: .circular(12),
              ),
              child: Text(
                context.l10n.documentation_preview_page_indicator(
                  currentPage + 1,
                  totalPages,
                ),
                style: AppTypography.semiBold.copyWith(
                  fontSize: 12,
                  color: AppColorsPalette.slate900,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
