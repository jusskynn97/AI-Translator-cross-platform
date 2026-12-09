import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/document_file.dart';
import 'package:flutter/material.dart';

class DocumentSelectionBottomSheet extends StatelessWidget {
  const DocumentSelectionBottomSheet({
    super.key,
    required this.file,
    required this.onPreview,
    required this.onTranslate,
    this.onChangeFile,
  });

  final DocumentFile file;
  final VoidCallback onPreview;
  final VoidCallback onTranslate;
  final VoidCallback? onChangeFile;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .vertical(top: .circular(24)),
      ),
      padding: .fromLTRB(24, 12, 24, MediaQuery.paddingOf(context).bottom + 20),
      child: Column(
        mainAxisSize: .min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColorsPalette.gray300,
              borderRadius: .circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            context.l10n.documentation_file_selected,
            style: AppTypography.bold.copyWith(
              fontSize: 20,
              color: AppColorsPalette.slate900,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 16),

          // File info card
          Container(
            width: .infinity,
            padding: const .all(16),
            decoration: BoxDecoration(
              color: AppColorsPalette.lavender50,
              borderRadius: .circular(16),
              border: .all(color: AppColorsPalette.lavender100, width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColorsPalette.white,
                    borderRadius: .circular(12),
                  ),
                  child: Center(
                    child: Image.asset(
                      AssetConstant.icon.document,
                      width: 20,
                      height: 20,
                      fit: .contain,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        file.name,
                        style: AppTypography.semiBold.copyWith(
                          fontSize: 15,
                          color: AppColorsPalette.slate900,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        file.summaryDescription,
                        style: AppTypography.medium.copyWith(
                          fontSize: 12,
                          color: AppColorsPalette.gray600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action buttons
          CommonButton.filled(
            cornerRadius: 16,
            height: 52,
            width: .infinity,
            text: context.l10n.documentation_translate_now_button,
            leadingIcon: const Icon(
              Icons.bolt_rounded,
              color: AppColorsPalette.white,
              size: 20,
            ),
            iconSpacingFromText: 8,
            onPressed: onTranslate,
          ),
          const SizedBox(height: 12),

          CommonButton.outline(
            cornerRadius: 16,
            height: 52,
            width: .infinity,
            text: context.l10n.documentation_preview_button,
            backgroundColor: AppColorsPalette.white,
            borderColor: AppColorsPalette.blue700,
            textStyle: AppTypography.semiBold.copyWith(
              color: AppColorsPalette.blue700,
            ),
            leadingIcon: const Icon(
              Icons.visibility_outlined,
              color: AppColorsPalette.blue700,
              size: 20,
            ),
            iconSpacingFromText: 8,
            onPressed: onPreview,
          ),

          if (onChangeFile != null) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onChangeFile,
              behavior: .opaque,
              child: Padding(
                padding: const .symmetric(vertical: 8),
                child: Text(
                  context.l10n.documentation_change_file,
                  style: AppTypography.medium.copyWith(
                    fontSize: 14,
                    color: AppColorsPalette.gray600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Future<void> show({
    required BuildContext context,
    required DocumentFile file,
    required VoidCallback onPreview,
    required VoidCallback onTranslate,
    VoidCallback? onChangeFile,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColorsPalette.transparent,
      builder: (bottomSheetContext) => DocumentSelectionBottomSheet(
        file: file,
        onPreview: () {
          Navigator.of(bottomSheetContext).pop();
          onPreview();
        },
        onTranslate: () {
          Navigator.of(bottomSheetContext).pop();
          onTranslate();
        },
        onChangeFile: onChangeFile != null
            ? () {
                Navigator.of(bottomSheetContext).pop();
                onChangeFile();
              }
            : null,
      ),
    );
  }
}
