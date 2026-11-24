import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class HistoryDetailActionButtons extends StatelessWidget {
  const HistoryDetailActionButtons({super.key, this.onDelete, this.onBack});

  final VoidCallback? onDelete;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .center,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          children: [
            CommonButton.filled(
              cornerRadius: 16,
              iconSpacingFromText: 8,
              width: .infinity,
              text: context.l10n.delete_from_history,
              backgroundColor: AppColorsPalette.red600,
              leadingIcon: Image.asset(
                AssetConstant.icon.deleteWhite,
                width: 20,
                height: 20,
                fit: .contain,
              ),
              onPressed: onDelete ?? () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 12),
            CommonButton.outline(
              cornerRadius: 16,
              text: context.l10n.back,
              backgroundColor: AppColorsPalette.transparent,
              borderColor: AppColorsPalette.gray250,
              textStyle: AppTypography.semiBold.copyWith(
                color: AppColorsPalette.gray800,
              ),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}
