import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_source_card.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_target_card.dart';
import 'package:flutter/widgets.dart';

class HistoryDetailMobileLayout extends StatelessWidget {
  const HistoryDetailMobileLayout({super.key, required this.item});

  final HistoryItemModel item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const ChangeLanguageBar(),
        const SizedBox(height: 24),
        HistoryDetailSourceCard(
          language: item.sourceLanguage,
          text: item.sourceText,
        ),
        const SizedBox(height: 16),
        HistoryDetailTargetCard(
          language: item.targetLanguage,
          text: item.targetText,
        ),
        const SizedBox(height: 32),
        const HistoryDetailActionButtons(),
      ],
    );
  }
}
