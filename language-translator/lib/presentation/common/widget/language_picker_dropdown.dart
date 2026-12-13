import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

// PopupMenuButton reserves a null route result for dismissal.
typedef _LanguageChoice = ({TranslationLanguage? language});

class LanguagePickerDropdown extends StatelessWidget {
  const LanguagePickerDropdown({
    super.key,
    required this.barWidth,
    required this.buttonHeight,
    required this.selectedLanguage,
    required this.showAutoDetect,
    required this.isSourceLanguage,
    required this.onLanguageSelected,
    required this.child,
    required this.listLanguage,
  });

  final double barWidth;
  final double buttonHeight;

  final TranslationLanguage? selectedLanguage;
  final List<TranslationLanguage> listLanguage;
  final bool showAutoDetect;
  final bool isSourceLanguage;
  final ValueChanged<TranslationLanguage?> onLanguageSelected;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: AppColorsPalette.transparent,
        highlightColor: AppColorsPalette.transparent,
        hoverColor: AppColorsPalette.transparent,
        splashFactory: NoSplash.splashFactory,
      ),
      child: PopupMenuButton<_LanguageChoice>(
        initialValue: (language: selectedLanguage),
        onSelected: (choice) => onLanguageSelected(choice.language),
        offset: Offset(0, buttonHeight),
        constraints: BoxConstraints(
          minWidth: barWidth / 2,
          maxWidth: barWidth / 2,
          maxHeight: context.h(320),
        ),
        color: AppColorsPalette.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: .circular(12)),
        itemBuilder: (context) {
          final items = <PopupMenuEntry<_LanguageChoice>>[];

          if (showAutoDetect) {
            items.add(
              PopupMenuItem<_LanguageChoice>(
                value: (language: null),
                child: _LanguageMenuItem(
                  label: context.l10n.auto_detect,
                  isSelected: isSourceLanguage && selectedLanguage == null,
                ),
              ),
            );
          }

          for (final language in listLanguage) {
            items.add(
              PopupMenuItem<_LanguageChoice>(
                value: (language: language),
                child: _LanguageMenuItem(
                  label: language.displayName,
                  isSelected: language == selectedLanguage,
                ),
              ),
            );
          }

          return items;
        },
        child: child,
      ),
    );
  }
}

class _LanguageMenuItem extends StatelessWidget {
  const _LanguageMenuItem({required this.label, required this.isSelected});

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: .ellipsis,
            style: isSelected
                ? AppTypography.bold.copyWith(
                    fontSize: context.lp(15, tablet: 18),
                    color: AppColorsPalette.blue800,
                  )
                : AppTypography.regular.copyWith(
                    fontSize: context.lp(15, tablet: 18),
                    color: AppColorsPalette.slate900,
                  ),
          ),
        ),
        if (isSelected)
          Padding(
            padding: const .only(left: 8),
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
