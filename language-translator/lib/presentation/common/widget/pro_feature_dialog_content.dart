import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

/// Dialog content prompting user that a feature requires a Pro subscription.
class ProFeatureDialogContent extends StatelessWidget {
  const ProFeatureDialogContent({
    super.key,
    required this.onUpgrade,
    required this.onCancel,
    this.title,
    this.description,
    this.iconAsset,
    this.upgradeButtonText,
    this.cancelButtonText,
  });

  /// Callback executed when the user confirms upgrading to Pro.
  final VoidCallback onUpgrade;

  /// Callback executed when the user cancels or dismisses the dialog.
  final VoidCallback onCancel;

  /// Optional custom title for the dialog.
  final String? title;

  /// Optional custom description for the dialog.
  final String? description;

  /// Optional icon asset path to display in the circular header.
  final String? iconAsset;

  /// Optional text for the upgrade button.
  final String? upgradeButtonText;

  /// Optional text for the cancel button.
  final String? cancelButtonText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(24),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(24),
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          // Icon Container
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColorsPalette.blue800.withValues(alpha: 0.12),
              shape: .circle,
              border: .all(
                color: AppColorsPalette.blue800.withValues(alpha: 0.25),
                width: 2,
              ),
            ),
            alignment: .center,
            child: Image.asset(
              iconAsset ?? AssetConstant.icon.documentNavbarWhite,
              width: 36,
              height: 36,
              color: AppColorsPalette.blue800,
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            title ?? context.l10n.document_pro_dialog_title,
            style: AppTypography.bold.copyWith(
              fontSize: 18,
              color: AppColorsPalette.slate900,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            description ?? context.l10n.document_pro_dialog_description,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              height: 1.45,
              color: AppColorsPalette.gray600,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 24),

          // Actions (Cancel / Upgrade)
          Row(
            children: [
              Expanded(
                child: CommonButton.outline(
                  height: 48,
                  cornerRadius: 14,
                  borderColor: AppColorsPalette.gray300,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  text:
                      cancelButtonText ??
                      context.l10n.document_pro_dialog_cancel,
                  textStyle: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(smallMobile: 12, 13, tablet: 15),
                    color: AppColorsPalette.gray700,
                  ),
                  onPressed: onCancel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CommonButton.filled(
                  height: 48,
                  cornerRadius: 14,
                  backgroundColor: AppColorsPalette.blue800,
                  padding: const .symmetric(horizontal: 8),
                  text:
                      upgradeButtonText ??
                      context.l10n.document_pro_dialog_upgrade,
                  textStyle: AppTypography.semiBold.copyWith(
                    fontSize: context.lp(smallMobile: 12, 13, tablet: 15),
                    color: AppColorsPalette.white,
                  ),
                  onPressed: onUpgrade,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
