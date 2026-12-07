import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class DocumentPreviewBottomSection extends StatelessWidget {
  const DocumentPreviewBottomSection({super.key, required this.onTranslate});

  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      padding: .fromLTRB(20, 16, 20, context.lp(16, smallMobile: 12)),
      decoration: const BoxDecoration(
        color: AppColorsPalette.white,
        border: Border(
          top: BorderSide(color: AppColorsPalette.gray250, width: 1),
        ),
      ),
      child: CommonButton.filled(
        cornerRadius: 16,
        height: 52,
        width: .infinity,
        text: context.l10n.documentation_translate_file_button,
        leadingIcon: const Icon(
          Icons.translate_rounded,
          color: AppColorsPalette.white,
          size: 20,
        ),
        iconSpacingFromText: 8,
        onPressed: onTranslate,
      ),
    );
  }
}
