import 'package:ai_language_translator/presentation/screen/history/history_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_state.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_view_model.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_header_section.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_item_card.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_search_bar.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_section_title.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryMobileLayout extends StatelessWidget {
  const HistoryMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryViewModel, HistoryState>(
      builder: (context, state) {
        final historyViewModel = context.read<HistoryViewModel>();
        final navigator = context.read<HistoryNavigator>();

        final pinnedItems = state.pinnedItems;
        final todayItems = state.todayItems;
        final moreItems = state.moreItems;
        final hasAnyItems =
            pinnedItems.isNotEmpty ||
            todayItems.isNotEmpty ||
            moreItems.isNotEmpty;

        return Column(
          crossAxisAlignment: .start,
          children: [
            HistorySearchBar(onChanged: historyViewModel.search),
            const SizedBox(height: 20),
            HistoryHeaderSection(
              onRecentPressed: () => historyViewModel.loadHistory(),
            ),
            const SizedBox(height: 20),

            if (!hasAnyItems)
              Container(
                width: .infinity,
                padding: const .symmetric(vertical: 48, horizontal: 24),
                alignment: .center,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    const Icon(
                      Icons.history,
                      size: 48,
                      color: AppColorsPalette.gray400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.searchQuery.isNotEmpty
                          ? context.l10n.history_no_search_results(
                              state.searchQuery,
                            )
                          : context.l10n.history_empty,
                      textAlign: TextAlign.center,
                      style: AppTypography.medium.copyWith(
                        fontSize: context.lp(14, tablet: 16),
                        color: AppColorsPalette.gray600,
                      ),
                    ),
                  ],
                ),
              ),

            // Pinned Section
            if (pinnedItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_pinned),
              const SizedBox(height: 12),
              ...pinnedItems.map(
                (item) => Padding(
                  padding: const .only(bottom: 12),
                  child: HistoryItemCard(
                    item: item,
                    onTap: () => navigator.goToHistoryDetail(item: item),
                    onTogglePin: () => historyViewModel.togglePin(item.id),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Today Section
            if (todayItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_today),
              const SizedBox(height: 12),
              ...todayItems.map(
                (item) => Padding(
                  padding: const .only(bottom: 12),
                  child: HistoryItemCard(
                    item: item,
                    onTap: () => navigator.goToHistoryDetail(item: item),
                    onTogglePin: () => historyViewModel.togglePin(item.id),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // More Section
            if (moreItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_more),
              const SizedBox(height: 12),
              ...moreItems.map(
                (item) => Padding(
                  padding: const .only(bottom: 12),
                  child: HistoryItemCard(
                    item: item,
                    onTap: () => navigator.goToHistoryDetail(item: item),
                    onTogglePin: () => historyViewModel.togglePin(item.id),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}
