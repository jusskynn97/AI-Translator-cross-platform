import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DocumentPreviewTextSection extends StatefulWidget {
  const DocumentPreviewTextSection({
    super.key,
    this.textExtractionFuture,
    this.initialText,
    required this.onOpenSystemViewer,
    this.showContainer = true,
  });

  final Future<String>? textExtractionFuture;
  final String? initialText;
  final VoidCallback onOpenSystemViewer;
  final bool showContainer;

  @override
  State<DocumentPreviewTextSection> createState() =>
      _DocumentPreviewTextSectionState();
}

class _DocumentPreviewTextSectionState
    extends State<DocumentPreviewTextSection> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialText != null) {
      return _buildTextContent(context, widget.initialText!);
    }

    return FutureBuilder<String>(
      future: widget.textExtractionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == .waiting) {
          return Center(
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
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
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
          );
        }

        return _buildTextContent(context, snapshot.data ?? '');
      },
    );
  }

  Widget _buildTextContent(BuildContext context, String text) {
    final textWidget = SelectableText(
      text,
      style: AppTypography.regular.copyWith(
        fontSize: context.lp(15, tablet: 17),
        height: 1.65,
        color: AppColorsPalette.slate900,
      ),
    );

    if (!widget.showContainer) {
      return SizedBox(
        height: context.lp(380, tablet: 500),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const .only(right: 8),
            child: textWidget,
          ),
        ),
      );
    }

    return Container(
      margin: const .all(16),
      padding: const .all(20),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250),
      ),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const .only(right: 8),
          child: textWidget,
        ),
      ),
    );
  }
}
