import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DocumentPreviewTextSection extends StatelessWidget {
  const DocumentPreviewTextSection({
    super.key,
    required this.textExtractionFuture,
    required this.onOpenSystemViewer,
  });

  final Future<String>? textExtractionFuture;
  final VoidCallback onOpenSystemViewer;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: textExtractionFuture,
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
                    onPressed: onOpenSystemViewer,
                  ),
                ],
              ),
            ),
          );
        }

        final text = snapshot.data ?? '';

        return Container(
          margin: const .all(16),
          padding: const .all(20),
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: .circular(16),
            border: .all(color: AppColorsPalette.gray250),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: AppTypography.regular.copyWith(
                fontSize: 15,
                height: 1.6,
                color: AppColorsPalette.slate900,
              ),
            ),
          ),
        );
      },
    );
  }
}
