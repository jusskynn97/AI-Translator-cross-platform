import 'dart:io';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class DocumentPreviewPdfSection extends StatefulWidget {
  const DocumentPreviewPdfSection({
    super.key,
    required this.file,
    required this.onOpenSystemViewer,
    this.initialPage = 0,
    this.onPageChanged,
    this.onRender,
  });

  final DocumentFile file;
  final VoidCallback onOpenSystemViewer;
  final int initialPage;
  final void Function(int page, int total)? onPageChanged;
  final void Function(int total)? onRender;

  @override
  State<DocumentPreviewPdfSection> createState() =>
      _DocumentPreviewPdfSectionState();
}

class _DocumentPreviewPdfSectionState extends State<DocumentPreviewPdfSection> {
  bool _isPdfReady = false;
  String? _pdfError;

  @override
  Widget build(BuildContext context) {
    final file = File(widget.file.path);
    if (!file.existsSync()) {
      return Center(
        child: Text(
          context.l10n.documentation_preview_error,
          style: AppTypography.medium.copyWith(
            color: AppColorsPalette.red600,
            fontSize: 14,
          ),
        ),
      );
    }

    return Stack(
      children: [
        PDFView(
          filePath: widget.file.path,
          enableSwipe: true,
          swipeHorizontal: false,
          autoSpacing: true,
          pageFling: true,
          pageSnap: true,
          defaultPage: widget.initialPage,
          fitPolicy: .BOTH,
          preventLinkNavigation: false,
          onRender: (pages) {
            setState(() {
              _isPdfReady = true;
            });
            widget.onRender?.call(pages ?? 0);
          },
          onError: (error) {
            setState(() {
              _pdfError = error.toString();
            });
          },
          onPageError: (page, error) {
            setState(() {
              _pdfError = '$page: ${error.toString()}';
            });
          },
          onPageChanged: (page, total) {
            widget.onPageChanged?.call(page ?? 0, total ?? 0);
          },
        ),
        if (!_isPdfReady && _pdfError == null)
          Container(
            color: AppColorsPalette.white,
            child: Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColorsPalette.blue700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.documentation_preview_loading,
                    style: AppTypography.medium.copyWith(
                      fontSize: 14,
                      color: AppColorsPalette.gray600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_pdfError != null)
          Center(
            child: Padding(
              padding: const .all(24),
              child: Column(
                mainAxisSize: .min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColorsPalette.red600,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.documentation_preview_error,
                    style: AppTypography.semiBold.copyWith(
                      fontSize: 16,
                      color: AppColorsPalette.slate900,
                    ),
                    textAlign: .center,
                  ),
                  const SizedBox(height: 16),
                  CommonButton.filled(
                    text: context.l10n.documentation_open_external,
                    onPressed: widget.onOpenSystemViewer,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
