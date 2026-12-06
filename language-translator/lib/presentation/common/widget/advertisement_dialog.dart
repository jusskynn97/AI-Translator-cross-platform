import 'package:flutter/material.dart';
import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

/// Callback signature for ad interaction events.
typedef OnAdAction = void Function(AdEvent event, Advertisement advertisement);

/// Content widget for the cross-promotion ad dialog.
class AdvertisementDialog extends StatelessWidget {
  const AdvertisementDialog({
    super.key,
    required this.advertisement,
    this.onAction,
  });

  final Advertisement advertisement;
  final OnAdAction? onAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 392),
      child: Container(
        padding: const .all(20),
        decoration: BoxDecoration(
          color: AppColorsPalette.white,
          borderRadius: .circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColorsPalette.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Align(
              alignment: .centerRight,
              child: InkWell(
                onTap: () => _handleAction(context, .skip),
                borderRadius: .circular(20),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColorsPalette.gray100,
                    shape: .circle,
                  ),
                  alignment: .center,
                  child: Image.asset(
                    AssetConstant.icon.cancelGray,
                    width: 16,
                    height: 16,
                    color: AppColorsPalette.gray600,
                  ),
                ),
              ),
            ),
            // Header: Sponsored badge & Close button
            if (advertisement.headline.isNotEmpty) ...[
              Text(
                advertisement.headline,
                style: AppTypography.bold.copyWith(
                  fontSize: 16,
                  color: AppColorsPalette.slate900,
                  height: 1.3,
                ),
                textAlign: .center,
                maxLines: 2,
                overflow: .ellipsis,
              ),
            ],
            const SizedBox(height: 14),
            // Promotion Image
            GestureDetector(
              onTap: () => _handleAction(context, .click),
              child: _AdPromotionImage(imageUrl: advertisement.imageUrl),
            ),
            const SizedBox(height: 20),
            // CTA Button
            CommonButton.filled(
              height: 48,
              cornerRadius: 14,
              width: .infinity,
              backgroundColor: AppColorsPalette.blue800,
              text: context.l10n.dialog_advertisement_download,
              textStyle: AppTypography.semiBold.copyWith(
                fontSize: context.lp(smallMobile: 13, 15, tablet: 16),
                color: AppColorsPalette.white,
              ),
              onPressed: () => _handleAction(context, .click),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, AdEvent event) {
    onAction?.call(event, advertisement);
    Navigator.of(context, rootNavigator: true).pop();
  }
}

/// Ad image container with smooth rounded corners, loading progress, and error state.
class _AdPromotionImage extends StatelessWidget {
  const _AdPromotionImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorsPalette.gray100,
          borderRadius: .circular(16),
          border: .all(color: AppColorsPalette.gray200, width: 1),
        ),
        child: ClipRRect(
          borderRadius: .circular(15),
          child: Image.network(
            imageUrl,
            fit: .cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: AppColorsPalette.gray100,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColorsPalette.blue800,
                    strokeWidth: 2.5,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColorsPalette.gray100,
              child: const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 44,
                  color: AppColorsPalette.gray400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
