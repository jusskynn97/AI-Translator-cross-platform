import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/widget/activity_item.dart';
import 'package:ai_language_translator/presentation/common/widget/clickable_text.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_state.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/history_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key, required this.isTablet});
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryViewModel, HistoryState>(
      builder: (context, state) {
        final recentItems = state.allItems.take(2).toList();
        if (recentItems.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  context.l10n.recent_activity,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(20, tablet: 24),
                    height: 28 / 20,
                    color: AppColorsPalette.slate900,
                  ),
                ),
                ClickableText(
                  text: context.l10n.view_all_history,
                  style: AppTypography.medium.copyWith(
                    fontSize: context.lp(14, tablet: 16),
                    height: 20 / 14,
                    color: AppColorsPalette.blue800,
                  ),
                  hitPadding: const .only(top: 18, left: 18, bottom: 18),
                  onTap: () {
                    context.pushNamed(RouterEndpoint.history.name);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isTablet)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .stretch,
                  spacing: 8,
                  children: recentItems.map((item) {
                    return Expanded(
                      child: ActivityItem(
                        isFavorite: item.isPinned,
                        sourceText: item.sourceText,
                        targetText: item.targetText,
                        languagePair: item.languagePair,
                        timeAgo: item.timeAgoDisplay,
                        onTap: () {
                          context.pushNamed(
                            RouterEndpoint.historyDetail.name,
                            extra: item,
                          );
                        },
                        onPlaySound: () {
                          final tts = GetIt.instance<TtsService>();
                          final lang = TranslationLanguage.fromNameOrCode(
                            item.targetLanguage,
                          );
                          tts.speak(item.targetText, language: lang);
                        },
                        onToggleFavorite: () {
                          context.read<HistoryViewModel>().togglePin(item.id);
                        },
                      ),
                    );
                  }).toList(),
                ),
              )
            else
              Column(
                mainAxisSize: .min,
                spacing: 8,
                children: recentItems.map((item) {
                  return ActivityItem(
                    isFavorite: item.isPinned,
                    sourceText: item.sourceText,
                    targetText: item.targetText,
                    languagePair: item.languagePair,
                    timeAgo: item.timeAgoDisplay,
                    onTap: () {
                      context.pushNamed(
                        RouterEndpoint.historyDetail.name,
                        extra: item,
                      );
                    },
                    onPlaySound: () {
                      final tts = GetIt.instance<TtsService>();
                      final lang = TranslationLanguage.fromNameOrCode(
                        item.targetLanguage,
                      );
                      tts.speak(item.targetText, language: lang);
                    },
                    onToggleFavorite: () {
                      context.read<HistoryViewModel>().togglePin(item.id);
                    },
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }
}
