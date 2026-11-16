import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/screen/history/history_mock_data.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_header_section.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_item_card.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_search_bar.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_section_title.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class HistoryTabletLayout extends StatelessWidget {
  const HistoryTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Column(
      crossAxisAlignment: .start,
      children: [
        HistorySearchBar(isLandscape: isLandscape),
        const SizedBox(height: 24),
        const HistoryHeaderSection(),
        const SizedBox(height: 24),

        // Pinned Section
        HistorySectionTitle(title: context.l10n.history_section_pinned),
        const SizedBox(height: 16),
        _buildTwoColumnGrid(
          HistoryMockData.pinnedItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 16),

        // Today Section
        HistorySectionTitle(title: context.l10n.history_section_today),
        const SizedBox(height: 16),
        _buildTwoColumnGrid(
          HistoryMockData.todayItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 16),

        // More Section
        HistorySectionTitle(title: context.l10n.history_section_more),
        const SizedBox(height: 16),
        _buildTwoColumnGrid(
          HistoryMockData.moreItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildTwoColumnGrid(List<HistoryItemModel> items, double spacing) {
    final List<Widget> rows = [];
    for (var i = 0; i < items.length; i += 2) {
      final firstItem = items[i];
      final secondItem = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: .only(bottom: spacing),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(child: HistoryItemCard(item: firstItem)),
              SizedBox(width: spacing),
              Expanded(
                child: secondItem != null
                    ? HistoryItemCard(item: secondItem)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: .start, children: rows);
  }
}
