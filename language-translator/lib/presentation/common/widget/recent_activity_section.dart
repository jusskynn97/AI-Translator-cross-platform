import 'package:ai_language_translator/presentation/common/widget/clickable_text.dart';
import 'package:ai_language_translator/presentation/common/widget/activity_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key, required this.isTablet});
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.edgeInsets(top: 16),
      child: Column(
        // spacing: 16,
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
                  // TODO: Handle view all history action
                },
              ),
            ],
          ),
          if (isTablet)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: List.generate(2, (index) => index).map((item) {
                  return Expanded(
                    // TODO: Remove mock data
                    child: ActivityItem(
                      isFavorite: false,
                      sourceText:
                          'Hello, this is the source text that was translated.',
                      targetText: 'Xin chào, đây là văn bản đích đã được dịch.',
                      languagePair: 'English → Vietnamese',
                      timeAgo: context.l10n.time_hour_ago(1),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            Column(
              mainAxisSize: .min,
              spacing: 8,
              children: List.generate(2, (index) => index).map((item) {
                // TODO: Remove mock data
                return ActivityItem(
                  isFavorite: false,
                  sourceText:
                      'Hello, this is the source text that was translated.',
                  targetText: 'Xin chào, đây là văn bản đích đã được dịch.',
                  languagePair: 'English → Vietnamese',
                  timeAgo: context.l10n.time_hour_ago(1),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
