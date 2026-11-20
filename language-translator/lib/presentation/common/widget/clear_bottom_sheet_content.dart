import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ClearBottomSheetContent extends StatelessWidget {
  const ClearBottomSheetContent({super.key, this.onConfirm, this.onCancel});

  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final bool effectiveIsLandscape =
        MediaQuery.orientationOf(context) == .landscape;

    return Container(
      decoration: const BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .vertical(top: .circular(24)),
      ),
      padding: const .fromLTRB(24, 12, 24, 24),
      child: Column(
        mainAxisSize: .min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColorsPalette.blue700,
              borderRadius: .circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            '${context.l10n.setting_clear_history}?',
            style: AppTypography.bold.copyWith(
              fontSize: 20,
              color: AppColorsPalette.slate900,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 8),

          // Description
          Text(
            context.l10n.setting_clear_history_description,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              color: AppColorsPalette.gray500,
              height: 1.4,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 24),

          // Action buttons
          _buildButtons(context, effectiveIsLandscape),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context, bool isLandscape) {
    final confirmBtn = CommonButton.filled(
      cornerRadius: 16,
      height: 52,
      width: .infinity,
      text: context.l10n.setting_clear_history,
      backgroundColor: AppColorsPalette.red600,
      leadingIcon: Image.asset(
        AssetConstant.icon.deleteWhite,
        width: 20,
        height: 20,
        fit: .contain,
      ),
      iconSpacingFromText: 8,
      onPressed: onConfirm,
    );

    final cancelBtn = CommonButton.outline(
      cornerRadius: 16,
      height: 52,
      width: .infinity,
      text: context.l10n.cancel,
      backgroundColor: AppColorsPalette.white,
      borderColor: AppColorsPalette.gray250,
      textStyle: AppTypography.semiBold.copyWith(
        color: AppColorsPalette.gray800,
      ),
      onPressed: onCancel ?? () => Navigator.of(context).pop(),
    );

    if (isLandscape) {
      return Row(
        children: [
          Expanded(child: cancelBtn),
          const SizedBox(width: 12),
          Expanded(child: confirmBtn),
        ],
      );
    }

    return Column(
      mainAxisSize: .min,
      children: [confirmBtn, const SizedBox(height: 12), cancelBtn],
    );
  }
}
