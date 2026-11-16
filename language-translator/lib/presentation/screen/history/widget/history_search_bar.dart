import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistorySearchBar extends StatelessWidget {
  const HistorySearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.isLandscape,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool? isLandscape;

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
      padding: context.edgeInsets(
        horizontal: isLandscape == true ? 10 : 16,
        vertical: 12,
      ),
      child: Row(
        children: [
          Image.asset(
            AssetConstant.icon.search,
            width: 20,
            height: 20,
            fit: .contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorHeight: 20,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(14, tablet: 16),
                color: AppColorsPalette.slate900,
              ),
              decoration: InputDecoration(
                hintText: context.l10n.history_search_placeholder,
                hintStyle: AppTypography.regular.copyWith(
                  fontSize: context.lp(14, tablet: 16),
                  fontStyle: .italic,
                  color: AppColorsPalette.lavender300,
                ),
                border: .none,
                isDense: true,
                contentPadding: const .symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
