import 'package:ai_language_translator/presentation/screen/history/history_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history/history_mock_data.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_header_section.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_item_card.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_search_bar.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_section_title.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryMobileLayout extends StatelessWidget {
  const HistoryMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        const HistorySearchBar(),
        const SizedBox(height: 20),
        const HistoryHeaderSection(),
        const SizedBox(height: 20),

        // Pinned Section
        HistorySectionTitle(title: context.l10n.history_section_pinned),
        const SizedBox(height: 12),
        ...HistoryMockData.pinnedItems.map(
          (item) => Padding(
            padding: const .only(bottom: 12),
            child: HistoryItemCard(
              item: item,
              onTap: () => context.read<HistoryNavigator>().goToHistoryDetail(
                item: item,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Today Section
        HistorySectionTitle(title: context.l10n.history_section_today),
        const SizedBox(height: 12),
        ...HistoryMockData.todayItems
            .take(2)
            .map(
              (item) => Padding(
                padding: const .only(bottom: 12),
                child: HistoryItemCard(
                  item: item,
                  onTap: () => context
                      .read<HistoryNavigator>()
                      .goToHistoryDetail(item: item),
                ),
              ),
            ),
        const SizedBox(height: 12),

        // More Section
        HistorySectionTitle(title: context.l10n.history_section_more),
        const SizedBox(height: 12),
        ...HistoryMockData.moreItems.map(
          (item) => Padding(
            padding: const .only(bottom: 12),
            child: HistoryItemCard(
              item: item,
              onTap: () => context.read<HistoryNavigator>().goToHistoryDetail(
                item: item,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
