import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_source_card.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_target_card.dart';
import 'package:flutter/widgets.dart';

class HistoryDetailTabletLayout extends StatelessWidget {
  const HistoryDetailTabletLayout({super.key, required this.item});

  final HistoryItemModel item;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const ChangeLanguageBar(),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: HistoryDetailSourceCard(
                language: item.sourceLanguage,
                text: item.sourceText,
              ),
            ),
            SizedBox(width: isLandscape ? 24.0 : 16.0),
            Expanded(
              child: HistoryDetailTargetCard(
                language: item.targetLanguage,
                text: item.targetText,
              ),
            ),
          ],
        ),
        SizedBox(height: isLandscape ? 40 : 32),
        const HistoryDetailActionButtons(),
      ],
    );
  }
}
