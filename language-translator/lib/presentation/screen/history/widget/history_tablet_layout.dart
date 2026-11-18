import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/screen/history/history_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history/history_mock_data.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_header_section.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_item_card.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_search_bar.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_section_title.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
          context,
          context.read<HistoryNavigator>(),
          HistoryMockData.pinnedItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 16),

        // Today Section
        HistorySectionTitle(title: context.l10n.history_section_today),
        const SizedBox(height: 16),
        _buildTwoColumnGrid(
          context,
          context.read<HistoryNavigator>(),
          HistoryMockData.todayItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 16),

        // More Section
        HistorySectionTitle(title: context.l10n.history_section_more),
        const SizedBox(height: 16),
        _buildTwoColumnGrid(
          context,
          context.read<HistoryNavigator>(),
          HistoryMockData.moreItems,
          isLandscape ? 20.0 : 16.0,
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildTwoColumnGrid(
    BuildContext context,
    HistoryNavigator navigator,
    List<HistoryItemModel> items,
    double spacing,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();

    final List<Widget> rows = [];
    for (var i = 0; i < items.length; i += 2) {
      final firstItem = items[i];
      final secondItem = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: HistoryItemCard(
                item: firstItem,
                onTap: () => navigator.goToHistoryDetail(item: firstItem),
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: secondItem != null
                  ? HistoryItemCard(
                      item: secondItem,
                      onTap: () =>
                          navigator.goToHistoryDetail(item: secondItem),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }

    return Column(crossAxisAlignment: .start, spacing: spacing, children: rows);
  }
}
