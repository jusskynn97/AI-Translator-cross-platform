import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'package:ai_language_translator/presentation/common/widget/translate_input_output_section.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/home_navigator.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_dictionary_cards.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeResultSection extends StatelessWidget {
  const HomeResultSection({
    super.key,
    required this.inputText,
    this.targetText = '',
    this.isEditing = false,
    this.isLoading = false,
    this.onClearInput,
    this.onEditInput,
    this.onChanged,
    this.isLandscape = false,
    this.isTablet = false,
  });

  final String inputText;
  final String targetText;
  final bool isEditing;
  final bool isLoading;
  final VoidCallback? onClearInput;
  final VoidCallback? onEditInput;
  final ValueChanged<String>? onChanged;
  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final result = context.select(
      (TranslationViewModel model) => model.state.translationResult,
    );
    return Column(
      children: [
        TranslateInputOutputSection(
          sourceText: inputText,
          targetText: targetText,
          isEditing: isEditing,
          isLoading: isLoading,
          isLandscape: isLandscape,
          onTap: onEditInput ?? () {},
          onChanged: onChanged ?? (_) {},
          onClear: onClearInput ?? () {},
          onReport: result == null
              ? null
              : () => context.read<HomeNavigator>().goToReportTranslation(
                  inputText,
                  result,
                ),
        ),

        if (result?.onDevice == true) const TranslationAttribution(),
        if (result != null && isDictionaryWord(inputText)) ...[
          context.verticalSpace(32),
          HomeDictionaryCards(
            key: ValueKey((inputText, result.sourceLanguage)),
            word: inputText,
            language: result.sourceLanguage,
            translatedText: result.translatedText,
            isLandscape: isLandscape,
          ),
        ],
      ],
    );
  }
}
