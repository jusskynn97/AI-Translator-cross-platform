import 'dart:io';

import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/language_picker_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/common/widget/language_picker_dropdown.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.fontSize,
    required this.selectorType,
    required this.barWidth,
    this.isConversation = false,
    this.speaker,
  });

  final double fontSize;
  final LanguageType selectorType;
  final double barWidth;
  final bool isConversation;
  final String? speaker;

  @override
  Widget build(BuildContext context) {
    final isSource = selectorType == .source;

    return BlocSelector<
      TranslationViewModel,
      TranslationState,
      TranslationLanguage?
    >(
      selector: (state) =>
          isSource ? state.sourceLanguage : state.targetLanguage,
      builder: (context, selectedLanguage) {
        final label = selectedLanguage?.displayName ?? context.l10n.auto_detect;

        final button = _LanguageButton(
          label: label,
          fontSize: fontSize,
          isConversation: isConversation,
          speaker: speaker,
        );

        // iOS → bottom sheet
        if (!Platform.isAndroid) {
          return GestureDetector(
            behavior: .opaque,
            onTap: () => DialogUtility.showBottomSheetModal(
              context: context,
              child: LanguagePickerBottomSheet(
                selectedLanguage: selectedLanguage,
                listLanguage: _languages,
                showAutoDetect: isSource,
                isSourceLanguage: isSource,
                onLanguageSelected: (language) =>
                    handleLanguageSelected(context, language),
              ),
            ),
            child: button,
          );
        }

        // Android → popup menu
        return LanguagePickerDropdown(
          barWidth: barWidth,
          buttonHeight: context.h(50),
          selectedLanguage: selectedLanguage,
          listLanguage: _languages,
          showAutoDetect: isSource,
          isSourceLanguage: isSource,
          onLanguageSelected: (language) =>
              handleLanguageSelected(context, language),
          child: button,
        );
      },
    );
  }

  // TODO: Remove get mock data
  static List<TranslationLanguage> get _languages => TranslationLanguage.values;

  /// Handle when change source language and target language
  void handleLanguageSelected(
    BuildContext context,
    TranslationLanguage? language,
  ) {
    final isSource = selectorType == .source;

    if (isSource) {
      context.read<TranslationViewModel>().setSourceLanguage(language);
    } else if (language != null) {
      context.read<TranslationViewModel>().setTargetLanguage(language);
    }
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.fontSize,
    required this.label,
    required this.isConversation,
    this.speaker,
  });

  final String label;
  final double fontSize;
  final bool isConversation;
  final String? speaker;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .center,
      child: !isConversation
          ? Row(
              mainAxisSize: .min,
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppTypography.regular.copyWith(
                      fontSize: fontSize,
                      height: 20 / fontSize,
                      color: AppColorsPalette.slate900,
                    ),
                  ),
                ),
                Image.asset(
                  AssetConstant.icon.downArrow,
                  width: context.lp(8, tablet: 12),
                  fit: .contain,
                ),
              ],
            )
          : Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .center,
              children: [
                Text(
                  speaker ?? '',
                  style: AppTypography.medium.copyWith(
                    fontSize: 10,
                    height: 15 / 10,
                    letterSpacing: 1,
                    color: AppColorsPalette.gray600,
                  ),
                ),
                Row(
                  mainAxisSize: .min,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: AppTypography.semiBold.copyWith(
                          fontSize: fontSize,
                          height: 28 / 20,
                          color: AppColorsPalette.slate900,
                        ),
                      ),
                    ),
                    Image.asset(
                      AssetConstant.icon.downArrow,
                      width: context.lp(8, tablet: 12),
                      fit: .contain,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
