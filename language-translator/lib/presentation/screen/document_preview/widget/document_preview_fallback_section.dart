import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DocumentPreviewFallbackSection extends StatelessWidget {
  const DocumentPreviewFallbackSection({
    super.key,
    required this.file,
    required this.onOpenSystemViewer,
  });

  final DocumentFile file;
  final VoidCallback onOpenSystemViewer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const .all(32),
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColorsPalette.lavender50,
                shape: .circle,
              ),
              child: Center(
                child: Image.asset(
                  AssetConstant.icon.document,
                  width: 32,
                  height: 32,
                  fit: .contain,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              file.name,
              style: AppTypography.semiBold.copyWith(
                fontSize: 16,
                color: AppColorsPalette.slate900,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.documentation_unsupported_preview,
              style: AppTypography.regular.copyWith(
                fontSize: 14,
                color: AppColorsPalette.gray600,
                height: 1.4,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 24),
            CommonButton.filled(
              text: context.l10n.documentation_open_external,
              leadingIcon: const Icon(
                Icons.open_in_new_rounded,
                color: AppColorsPalette.white,
                size: 18,
              ),
              iconSpacingFromText: 8,
              onPressed: onOpenSystemViewer,
            ),
          ],
        ),
      ),
    );
  }
}
