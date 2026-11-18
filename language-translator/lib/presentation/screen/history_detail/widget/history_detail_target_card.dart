import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryDetailTargetCard extends StatelessWidget {
  const HistoryDetailTargetCard({
    super.key,
    required this.language,
    required this.text,
    this.onCopy,
    this.onSpeak,
    this.onMore,
  });

  final String language;
  final String text;
  final VoidCallback? onCopy;
  final VoidCallback? onSpeak;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(20),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      padding: context.edgeInsets(all: 16),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Text(
            language.toUpperCase(),
            style: AppTypography.bold.copyWith(
              fontSize: context.lp(12, tablet: 14),
              color: AppColorsPalette.gray800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: context.edgeInsets(all: 16),
            decoration: BoxDecoration(
              color: AppColorsPalette.blue50,
              borderRadius: .circular(16),
            ),
            child: Text(
              text,
              style: AppTypography.medium.copyWith(
                fontSize: context.lp(15, tablet: 17),
                color: AppColorsPalette.blue900,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onCopy,
                    icon: Image.asset(
                      AssetConstant.icon.copyBlue,
                      width: 20,
                      height: 20,
                      fit: .contain,
                    ),
                    padding: .zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onSpeak,
                    icon: Image.asset(
                      AssetConstant.icon.soundBlue,
                      width: 20,
                      height: 20,
                      fit: .contain,
                    ),
                    padding: .zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: onMore,
                icon: Image.asset(
                  AssetConstant.icon.threeDotBlue,
                  width: 20,
                  height: 20,
                  fit: .contain,
                ),
                padding: .zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
