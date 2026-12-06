import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

/// Dialog content informing the user that a feature is coming soon.
class ComingSoonDialogContent extends StatelessWidget {
  const ComingSoonDialogContent({
    super.key,
    required this.onClose,
    this.title,
    this.description,
    this.iconAsset,
    this.buttonText,
  });

  /// Callback executed when the user closes or dismisses the dialog.
  final VoidCallback onClose;

  /// Optional custom title for the dialog.
  final String? title;

  /// Optional custom description for the dialog.
  final String? description;

  /// Optional icon asset path to display in the circular header.
  final String? iconAsset;

  /// Optional text for the primary action button.
  final String? buttonText;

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
              iconAsset ?? AssetConstant.icon.conversationNavbarWhite,
              width: 36,
              height: 36,
              color: AppColorsPalette.blue800,
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            title ?? context.l10n.conversation_coming_soon_dialog_title,
            style: AppTypography.bold.copyWith(
              fontSize: 18,
              color: AppColorsPalette.slate900,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            description ??
                context.l10n.conversation_coming_soon_dialog_description,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              height: 1.45,
              color: AppColorsPalette.gray600,
            ),
            textAlign: .center,
          ),
          const SizedBox(height: 24),

          // Action Button (Got It)
          CommonButton.filled(
            height: 48,
            cornerRadius: 14,
            width: .infinity,
            backgroundColor: AppColorsPalette.blue800,
            text:
                buttonText ??
                context.l10n.conversation_coming_soon_dialog_button,
            textStyle: AppTypography.semiBold.copyWith(
              fontSize: 15,
              color: AppColorsPalette.white,
            ),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
