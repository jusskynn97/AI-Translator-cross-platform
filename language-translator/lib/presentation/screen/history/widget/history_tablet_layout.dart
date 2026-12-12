import 'package:ai_language_translator/domain/model/history_item_model.dart';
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

class HistoryTabletLayout extends StatelessWidget {
  const HistoryTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    final spacing = isLandscape ? 20.0 : 16.0;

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
            HistorySearchBar(
              isLandscape: isLandscape,
              onChanged: historyViewModel.search,
            ),
            const SizedBox(height: 24),
            HistoryHeaderSection(
              onRecentPressed: () => historyViewModel.loadHistory(),
            ),
            const SizedBox(height: 24),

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
                      size: 56,
                      color: AppColorsPalette.gray400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.searchQuery.isNotEmpty
                          ? context.l10n.history_no_search_results(
                              state.searchQuery,
                            )
                          : context.l10n.history_empty,
                      textAlign: .center,
                      style: AppTypography.medium.copyWith(
                        fontSize: context.lp(16, tablet: 18),
                        color: AppColorsPalette.gray600,
                      ),
                    ),
                  ],
                ),
              ),

            // Pinned Section
            if (pinnedItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_pinned),
              const SizedBox(height: 16),
              _buildTwoColumnGrid(
                context,
                navigator,
                historyViewModel,
                pinnedItems,
                spacing,
              ),
              const SizedBox(height: 16),
            ],

            // Today Section
            if (todayItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_today),
              const SizedBox(height: 16),
              _buildTwoColumnGrid(
                context,
                navigator,
                historyViewModel,
                todayItems,
                spacing,
              ),
              const SizedBox(height: 16),
            ],

            // More Section
            if (moreItems.isNotEmpty) ...[
              HistorySectionTitle(title: context.l10n.history_section_more),
              const SizedBox(height: 16),
              _buildTwoColumnGrid(
                context,
                navigator,
                historyViewModel,
                moreItems,
                spacing,
              ),
            ],
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }

  Widget _buildTwoColumnGrid(
    BuildContext context,
    HistoryNavigator navigator,
    HistoryViewModel viewModel,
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
                onTogglePin: () => viewModel.togglePin(firstItem.id),
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: secondItem != null
                  ? HistoryItemCard(
                      item: secondItem,
                      onTap: () =>
                          navigator.goToHistoryDetail(item: secondItem),
                      onTogglePin: () => viewModel.togglePin(secondItem.id),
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
