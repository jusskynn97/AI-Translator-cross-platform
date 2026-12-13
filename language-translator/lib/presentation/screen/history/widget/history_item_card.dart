import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/history_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryItemCard extends StatelessWidget {
  const HistoryItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onTogglePin,
  });

  final HistoryItemModel item;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePin;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColorsPalette.black.withValues(alpha: .05),
            blurRadius: 2,
            spreadRadius: 0,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: AppColorsPalette.transparent,
        borderRadius: .circular(16),
        clipBehavior: .antiAlias,
        child: InkWell(
          splashColor: AppColorsPalette.blue50,
          highlightColor: AppColorsPalette.blue50,
          onTap: onTap,
          child: Padding(
            padding: context.edgeInsets(all: 16),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                // Header Row: Language Pair & Star Icon
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.languagePair,
                        style: AppTypography.regular.copyWith(
                          fontSize: context.lp(12, tablet: 14),
                          color: AppColorsPalette.gray600,
                        ),
                      ),
                    ),
                    CommonButton.outline(
                      onPressed: onTogglePin,
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        item.isPinned
                            ? AssetConstant.icon.starBlue
                            : AssetConstant.icon.starGray,
                        width: 18,
                        height: 18,
                        fit: .contain,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Source Text
                Text(
                  item.sourceText,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: AppTypography.medium.copyWith(
                    fontSize: context.lp(14, tablet: 16),
                    height: 20 / 14,
                    color: AppColorsPalette.slate700,
                  ),
                ),
                const SizedBox(height: 6),

                // Target Text
                Text(
                  item.targetText,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: AppTypography.regular.copyWith(
                    fontSize: context.lp(14, tablet: 16),
                    height: 20 / 14,
                    color: AppColorsPalette.blue900,
                  ),
                ),
                const SizedBox(height: 14),

                // Footer Row: Timestamp & Arrow Right
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(
                      item.timeAgoDisplay,
                      style: AppTypography.regular.copyWith(
                        fontSize: context.lp(12, tablet: 14),
                        color: AppColorsPalette.lavender300,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColorsPalette.gray500,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
