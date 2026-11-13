import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/cupertino.dart';

class LanguagePickerBottomSheet extends StatelessWidget {
  const LanguagePickerBottomSheet({
    super.key,
    required this.selectedLanguage,
    required this.onLanguageSelected,
    this.showAutoDetect = false,
    this.isSourceLanguage = false,
    required this.listLanguage,
  });

  final TranslationLanguage? selectedLanguage;
  final List<TranslationLanguage> listLanguage;
  final ValueChanged<TranslationLanguage?> onLanguageSelected;
  final bool showAutoDetect;
  final bool isSourceLanguage;

  @override
  Widget build(BuildContext context) {
    final double itemFontSize = context.lp(16, tablet: 20);
    final bool isAutoDetectSelected =
        isSourceLanguage && selectedLanguage == null;

    return CupertinoActionSheet(
      title: Text(
        context.l10n.select_language,
        style: AppTypography.bold.copyWith(
          fontSize: context.lp(20, tablet: 22),
          color: AppColorsPalette.slate900,
        ),
      ),
      actions: [
        if (showAutoDetect)
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              onLanguageSelected(null);
            },
            child: _buildActionItem(
              label: context.l10n.auto_detect,
              isSelected: isAutoDetectSelected,
              fontSize: itemFontSize,
            ),
          ),

        ...listLanguage.map((language) {
          final isSelected = language == selectedLanguage;

          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              onLanguageSelected(language);
            },
            child: _buildActionItem(
              label: language.displayName,
              isSelected: isSelected,
              fontSize: itemFontSize,
            ),
          );
        }),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDestructiveAction: true,
        onPressed: () => Navigator.pop(context),
        child: Text(
          context.l10n.cancel,
          style: AppTypography.semiBold.copyWith(
            fontSize: itemFontSize,
            color: AppColorsPalette.red600,
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required String label,
    required bool isSelected,
    required double fontSize,
  }) {
    return Stack(
      alignment: .center,
      children: [
        Text(
          label,
          style: isSelected
              ? AppTypography.bold.copyWith(
                  fontSize: fontSize,
                  color: AppColorsPalette.blue800,
                )
              : AppTypography.regular.copyWith(
                  fontSize: fontSize,
                  color: AppColorsPalette.slate900,
                ),
        ),

        if (isSelected)
          Align(
            alignment: .centerRight,
            child: Image.asset(
              AssetConstant.icon.tickBlue,
              width: 16,
              height: 16,
            ),
          ),
      ],
    );
  }
}
