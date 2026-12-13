import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/document_preview_navigator.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_bottom_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_docx_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_fallback_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_header_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_pdf_section.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_text_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DocumentPreviewViewContent extends StatefulWidget {
  const DocumentPreviewViewContent({
    super.key,
    required this.file,
    this.onTranslate,
    this.documentService,
  });

  final DocumentFile file;
  final VoidCallback? onTranslate;
  final DocumentService? documentService;

  @override
  State<DocumentPreviewViewContent> createState() =>
      _DocumentPreviewViewContentState();
}

class _DocumentPreviewViewContentState
    extends State<DocumentPreviewViewContent> {
  late final DocumentService _documentService;
  int _totalPages = 0;
  int _currentPage = 0;
  Future<String>? _textExtractionFuture;

  @override
  void initState() {
    super.initState();
    _documentService = widget.documentService ?? GetIt.I<DocumentService>();
    if (widget.file.isText) {
      _textExtractionFuture = _documentService.extractText(widget.file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsPalette.gray100,
      appBar: CommonAppBar(
        title: widget.file.name,
        centerTitle: true,
        connectStatus: false,
        onBackPressed: () =>
            context.read<DocumentPreviewNavigator>().goBack(false),
        trailingIcon: const Icon(
          Icons.open_in_new_rounded,
          color: AppColorsPalette.slate900,
          size: 20,
        ),
        onTrailingPressed: _openSystemViewer,
      ),
      body: SafeArea(
        child: Column(
          children: [
            DocumentPreviewHeaderSection(
              file: widget.file,
              currentPage: _currentPage,
              totalPages: _totalPages,
            ),
            Expanded(child: _buildPreviewContent()),
            DocumentPreviewBottomSection(onTranslate: _handleTranslate),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (widget.file.isPdf) {
      return DocumentPreviewPdfSection(
        file: widget.file,
        initialPage: _currentPage,
        onOpenSystemViewer: _openSystemViewer,
        onRender: (pages) {
          setState(() {
            _totalPages = pages;
          });
        },
        onPageChanged: (page, total) {
          setState(() {
            _currentPage = page;
            _totalPages = total;
          });
        },
      );
    } else if (widget.file.isDocx) {
      return DocumentPreviewDocxSection(
        file: widget.file,
        onOpenSystemViewer: _openSystemViewer,
      );
    } else if (widget.file.isText) {
      return DocumentPreviewTextSection(
        textExtractionFuture: _textExtractionFuture,
        onOpenSystemViewer: _openSystemViewer,
      );
    } else {
      return DocumentPreviewFallbackSection(
        file: widget.file,
        onOpenSystemViewer: _openSystemViewer,
      );
    }
  }

  void _handleTranslate() {
    context.read<DocumentPreviewNavigator>().goBack(true);
    widget.onTranslate?.call();
  }

  Future<void> _openSystemViewer() async {
    await _documentService.openWithSystemViewer(widget.file.path);
  }
}
