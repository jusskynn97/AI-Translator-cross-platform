import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class OfflineStorageCard extends StatelessWidget {
  const OfflineStorageCard({super.key, required this.storageUsed});

  final double storageUsed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(20),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(width: 1, color: AppColorsPalette.gray250),
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          // Storage Usage Header
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.setting_offline_storage,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(20, tablet: 22),
                    height: 28 / 20,
                    color: AppColorsPalette.slate900,
                  ),
                ),
              ),
              Image.asset(
                AssetConstant.icon.storage,
                width: 22,
                height: 16,
                fit: .contain,
              ),
            ],
          ),
          const TranslationAttribution(),
          SizedBox(height: context.h(16)),

          Text(
            '${(storageUsed * 1024).round()} MB estimated for downloaded translation models',
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(14, tablet: 15),
              height: 20 / 14,
              color: AppColorsPalette.gray500,
            ),
          ),
        ],
      ),
    );
  }
}
