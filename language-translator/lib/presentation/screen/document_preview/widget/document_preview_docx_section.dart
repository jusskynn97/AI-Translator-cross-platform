import 'dart:io';

import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:docx_file_viewer/docx_file_viewer.dart';
import 'package:flutter/material.dart';

class DocumentPreviewDocxSection extends StatefulWidget {
  const DocumentPreviewDocxSection({
    super.key,
    required this.file,
    required this.onOpenSystemViewer,
  });

  final DocumentFile file;
  final VoidCallback onOpenSystemViewer;

  @override
  State<DocumentPreviewDocxSection> createState() =>
      _DocumentPreviewDocxSectionState();
}

class _DocumentPreviewDocxSectionState
    extends State<DocumentPreviewDocxSection> {
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              CommonButton.filled(
                text: context.l10n.documentation_open_external,
                onPressed: widget.onOpenSystemViewer,
              ),
            ],
          ),
        ),
      );
    }

    return DocxView(
      file: File(widget.file.path),
      config: const DocxViewConfig(
        pageMode: DocxPageMode.paged,
        backgroundColor: AppColorsPalette.gray100,
      ),
      onError: (_) {
        if (mounted) setState(() => _hasError = true);
      },
    );
  }
}
