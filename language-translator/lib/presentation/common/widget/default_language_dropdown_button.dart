import 'dart:io';

import 'package:ai_language_translator/presentation/common/widget/language_picker_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/common/widget/language_picker_dropdown.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DefaultLanguageDropdownButton extends StatelessWidget {
  const DefaultLanguageDropdownButton({
    super.key,
    required this.language,
    required this.isSource,
    required this.buttonHeight,
    required this.onLanguageSelected,
    this.labelFontSize,
    this.labelHeight,
  });

  final TranslationLanguage language;
  final bool isSource;
  final double buttonHeight;
  final ValueChanged<TranslationLanguage> onLanguageSelected;
  final double? labelFontSize;
  final double? labelHeight;

  @override
  Widget build(BuildContext context) {
    final labelFont = labelFontSize ?? context.lp(16.0, tablet: 18.0);
    final labelH = labelHeight ?? context.lp(24 / 16, tablet: 28 / 18);

    return LayoutBuilder(
      builder: (context, constraints) {
        final button = Container(
          height: buttonHeight,
          padding: context.edgeInsets(horizontal: 16),
          decoration: BoxDecoration(
            color: isSource
                ? AppColorsPalette.gray100
                : AppColorsPalette.blue50,
            borderRadius: .circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  language.displayName,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: labelFont,
                    height: labelH,
                    color: isSource
                        ? AppColorsPalette.slate900
                        : AppColorsPalette.blue900,
                  ),
                ),
              ),
              Image.asset(
                AssetConstant.icon.downArrow,
                width: context.lp(12.0, tablet: 14.0),
                fit: .contain,
              ),
            ],
          ),
        );

        if (!Platform.isAndroid) {
          return GestureDetector(
            behavior: .opaque,
            onTap: () => DialogUtility.showBottomSheetModal(
              context: context,
              child: LanguagePickerBottomSheet(
                selectedLanguage: language,
                listLanguage: _languages,
                showAutoDetect: false,
                isSourceLanguage: false,
                onLanguageSelected: (v) =>
                    v != null ? onLanguageSelected(v) : null,
              ),
            ),
            child: button,
          );
        }

        return LanguagePickerDropdown(
          /// Multiply for two because in LanguagePickerDropdown it divide by 2
          /// And in this case we need LanguagePickerDropdown have
          /// the same width with DefaultLanguageDropdownButton
          barWidth: constraints.maxWidth * 2,
          buttonHeight: buttonHeight,
          selectedLanguage: language,
          listLanguage: _languages,
          showAutoDetect: false,
          isSourceLanguage: false,
          onLanguageSelected: (v) => v != null ? onLanguageSelected(v) : null,
          child: button,
        );
      },
    );
  }

  // TODO: Remove get mock data
  static List<TranslationLanguage> get _languages => TranslationLanguage.values;
}
