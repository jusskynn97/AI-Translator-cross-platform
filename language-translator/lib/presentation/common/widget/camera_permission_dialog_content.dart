import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

/// Dialog content prompting user to grant camera permissions in app settings.
class CameraPermissionDialogContent extends StatelessWidget {
  const CameraPermissionDialogContent({
    super.key,
    required this.onYes,
    required this.onCancel,
  });

  /// Callback executed when the user confirms opening settings.
  final VoidCallback onYes;

  /// Callback executed when the user dismisses or cancels the dialog.
  final VoidCallback onCancel;

  /// Builds the permission prompt modal with camera icon and action buttons.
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
              AssetConstant.icon.cameraNavbarWhite,
              width: 36,
              height: 36,
              color: AppColorsPalette.blue800,
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            context.l10n.camera_permission_dialog_title,
            style: AppTypography.bold.copyWith(
              fontSize: 18,
              color: AppColorsPalette.slate900,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            context.l10n.camera_permission_dialog_description,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              height: 1.45,
              color: AppColorsPalette.gray600,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 24),

          // Actions (Cancel / Yes)
          Row(
            children: [
              Expanded(
                child: CommonButton.outline(
                  height: 48,
                  cornerRadius: 14,
                  borderColor: AppColorsPalette.gray300,
                  text: context.l10n.cancel,
                  textStyle: AppTypography.semiBold.copyWith(
                    fontSize: 15,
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
                  text: context.l10n.camera_permission_dialog_yes,
                  textStyle: AppTypography.semiBold.copyWith(
                    fontSize: 15,
                    color: AppColorsPalette.white,
                  ),
                  onPressed: onYes,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
