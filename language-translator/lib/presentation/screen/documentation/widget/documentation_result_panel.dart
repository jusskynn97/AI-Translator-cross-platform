import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_fallback_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_pdf_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_text_section.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DocumentationResultPanel extends StatelessWidget {
  const DocumentationResultPanel({
    super.key,
    required this.language,
    required this.translatedText,
    this.file,
  });

  /// The language of the translated text
  final String language;

  /// The translated text to be displayed in the panel
  final String translatedText;

  /// The document file to preview
  final DocumentFile? file;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          // Header section with language label and action buttons
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 5),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                // Language label
                Text(
                  language.toUpperCase(),
                  style: AppTypography.bold.copyWith(
                    fontSize: context.lp(12, tablet: 14),
                    height: 16 / 12,
                    color: AppColorsPalette.slate900,
                  ),
                ),
                // Action buttons (play sound and three dots)
                Row(
                  children: [
                    CommonButton.outline(
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.soundGray,
                        width: 15,
                      ),
                      onPressed: () {
                        // TODO: Handle play sound action
                      },
                    ),
                    CommonButton.outline(
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.threeDotGray,
                        width: 3,
                      ),
                      onPressed: () {
                        // TODO: Handle three dot action
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: AppColorsPalette.gray100, height: 1),

          // Content section with preview and copy button
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                _buildPreviewContent(context),
                // Copy button to copy the translated text to clipboard
                CommonButton.outline(
                  text: context.l10n.copy,
                  iconSpacingFromText: 6,
                  textStyle: AppTypography.medium.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppColorsPalette.blue800,
                  ),
                  padding: const .symmetric(vertical: 6, horizontal: 16),
                  height: 34,
                  borderColor: AppColorsPalette.blue800,
                  onPressed: () {
                    // TODO: Implement copy to clipboard functionality
                  },
                  cornerRadius: 9999,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.copyBlue,
                    width: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent(BuildContext context) {
    DocumentFile? effectiveFile = file;
    try {
      effectiveFile ??= context.select<DocumentationViewModel, DocumentFile?>(
        (vm) => vm.state.selectedFile,
      );
    } catch (_) {
      effectiveFile = file;
    }

    if (effectiveFile == null) {
      return DocumentPreviewTextSection(
        initialText: translatedText,
        showContainer: false,
        onOpenSystemViewer: () {},
      );
    }

    if (effectiveFile.isPdf) {
      return SizedBox(
        height: context.lp(480, tablet: 620),
        child: ClipRRect(
          borderRadius: .circular(12),
          child: DocumentPreviewPdfSection(
            file: effectiveFile,
            swipeHorizontal: false,
            showPaginationBar: true,
            onOpenSystemViewer: () => GetIt.I<DocumentService>()
                .openWithSystemViewer(effectiveFile!.path),
          ),
        ),
      );
    } else if (effectiveFile.isDocx || effectiveFile.isText) {
      return DocumentPreviewTextSection(
        textExtractionFuture: GetIt.I<DocumentService>().extractText(
          effectiveFile.path,
        ),
        showContainer: false,
        onOpenSystemViewer: () => GetIt.I<DocumentService>()
            .openWithSystemViewer(effectiveFile!.path),
      );
    } else {
      return DocumentPreviewFallbackSection(
        file: effectiveFile,
        onOpenSystemViewer: () => GetIt.I<DocumentService>()
            .openWithSystemViewer(effectiveFile!.path),
      );
    }
  }
}
