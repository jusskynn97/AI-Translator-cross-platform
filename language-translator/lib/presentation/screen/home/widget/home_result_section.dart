import 'package:ai_language_translator/presentation/common/widget/translate_input_output_section.dart';
import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeResultSection extends StatelessWidget {
  const HomeResultSection({
    super.key,
    required this.inputText,
    this.targetText = '',
    required this.showInformationCards,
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
  final bool showInformationCards;
  final bool isEditing;
  final bool isLoading;
  final VoidCallback? onClearInput;
  final VoidCallback? onEditInput;
  final ValueChanged<String>? onChanged;
  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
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
        ),

        if (showInformationCards) ...[
          context.verticalSpace(32),
          _informationCards(context),
        ],
      ],
    );
  }

  Widget _informationCards(BuildContext context) {
    // TODO: Replace mock content with real dictionary/example data
    final cards = [
      WordDetailCard(
        title: context.l10n.title_example_card,
        content: inputText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.title_translation_card,
        content: inputText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.title_definition_card,
        content: inputText,
        isLandscape: isLandscape,
      ),
    ];

    if (isLandscape) {
      return Row(
        spacing: 16,
        children: cards.map((card) => Expanded(child: card)).toList(),
      );
    }

    return Column(spacing: 16, children: [...cards]);
  }
}
