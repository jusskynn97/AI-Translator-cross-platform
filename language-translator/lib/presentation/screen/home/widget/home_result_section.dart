import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/card_input_output_result.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeResultSection extends StatelessWidget {
  const HomeResultSection({
    super.key,
    required this.inputText,
    required this.showInformationCards,
    this.onClearInput,
    this.onEditInput,
    this.isLandscape = false,
    this.isTablet = false,
  });

  final String inputText;
  final bool showInformationCards;
  final VoidCallback? onClearInput;
  final VoidCallback? onEditInput;
  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    /// Mock data
    final language1 = 'English';
    final language2 = 'VietNamese';
    final textContent2 = 'Tôi cần đến sân bay càng sớm càng tốt.';
    return Column(
      children: [
        // Card input
        CardInputOutputResult(
          language: language1,
          textContent: inputText,
          isInput: true,
          isLandscape: isLandscape,
          onClearInput: onClearInput,
          onTapTextContent: onEditInput,
        ),

        context.verticalSpace(16),

        // Card output
        CardInputOutputResult(
          language: language2,
          textContent: textContent2,
          isInput: false,
          isLandscape: isLandscape,
        ),

        if (showInformationCards) ...[
          context.verticalSpace(32),
          _informationCards(context),
        ],
      ],
    );
  }

  Widget _informationCards(BuildContext context) {
    final cards = [
      WordDetailCard(
        title: context.l10n.home_title_example_card,
        content: inputText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.home_title_translation_card,
        content: inputText,
        isLandscape: isLandscape,
      ),
      WordDetailCard(
        title: context.l10n.home_title_definition_card,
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
