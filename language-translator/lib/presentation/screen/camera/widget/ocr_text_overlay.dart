import 'package:ai_language_translator/domain/model/ocr_text_block.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Overlay popup shown when an OCR bounding box is tapped.
///
/// Displays the recognised text with a speaker icon without a capsule indicator.
///
/// Only reads [CameraState.selectedBlock] — does not trigger full rebuilds.
class OcrTextOverlay extends StatelessWidget {
  const OcrTextOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CameraViewModel, CameraState, OcrTextBlock?>(
      selector: (state) => state.selectedBlock,
      builder: (context, selectedBlock) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: selectedBlock == null
              ? const SizedBox.shrink()
              : _OcrOverlayContent(
                  key: ValueKey(selectedBlock.text),
                  block: selectedBlock,
                ),
        );
      },
    );
  }
}

class _OcrOverlayContent extends StatelessWidget {
  const _OcrOverlayContent({super.key, required this.block});

  final OcrTextBlock block;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<CameraViewModel>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final previewSize = Size(constraints.maxWidth, constraints.maxHeight);

        return ValueListenableBuilder<awesome.AnalysisImage?>(
          valueListenable: viewModel.lastAnalysisImage,
          builder: (context, analysisImage, _) {
            return ValueListenableBuilder<awesome.AnalysisPreview?>(
              valueListenable: viewModel.analysisPreview,
              builder: (context, preview, _) {
                if (analysisImage == null || preview == null) {
                  return const SizedBox.shrink();
                }

                // Compute the bounding rect in canvas/screen space.
                final scaledRect = _computeRect(
                  block: block,
                  analysisImage: analysisImage,
                  preview: preview,
                );

                return Stack(
                  children: [
                    _PositionedPopup(
                      scaledRect: scaledRect,
                      block: block,
                      previewSize: previewSize,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  /// Converts block bounding box corners to canvas space and returns the
  /// axis-aligned [Rect] using [AnalysisPreview.convertFromImage].
  static Rect _computeRect({
    required OcrTextBlock block,
    required awesome.AnalysisImage analysisImage,
    required awesome.AnalysisPreview preview,
  }) {
    final List<Offset> points;

    if (block.cornerPoints.length >= 4) {
      points = block.cornerPoints
          .map(
            (pt) => preview.convertFromImage(
              Offset(pt.x.toDouble(), pt.y.toDouble()),
              analysisImage,
            ),
          )
          .toList();
    } else {
      final rect = block.boundingBox;
      points = [
        preview.convertFromImage(Offset(rect.left, rect.top), analysisImage),
        preview.convertFromImage(Offset(rect.right, rect.top), analysisImage),
        preview.convertFromImage(
          Offset(rect.right, rect.bottom),
          analysisImage,
        ),
        preview.convertFromImage(Offset(rect.left, rect.bottom), analysisImage),
      ];
    }

    if (points.isEmpty) return Rect.zero;

    double minX = points[0].dx;
    double maxX = points[0].dx;
    double minY = points[0].dy;
    double maxY = points[0].dy;

    for (var i = 1; i < points.length; i++) {
      if (points[i].dx < minX) minX = points[i].dx;
      if (points[i].dx > maxX) maxX = points[i].dx;
      if (points[i].dy < minY) minY = points[i].dy;
      if (points[i].dy > maxY) maxY = points[i].dy;
    }

    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }
}

/// Positions the popup card above (or below) the tapped block.
class _PositionedPopup extends StatelessWidget {
  const _PositionedPopup({
    required this.scaledRect,
    required this.block,
    required this.previewSize,
  });

  static const double _popupHeight = 56.0;
  static const double _gap = 6.0;
  static const double _totalAbove = _popupHeight + _gap;

  final Rect scaledRect;
  final OcrTextBlock block;
  final Size previewSize;

  @override
  Widget build(BuildContext context) {
    final screenWidth = previewSize.width;

    // Prefer showing popup above the block; fall back to below.
    final showAbove = scaledRect.top >= _totalAbove + 8;

    final popupTop = showAbove
        ? scaledRect.top - _totalAbove
        : scaledRect.bottom + _gap;

    // Horizontal: centre on block, but clamp to screen edges
    const hPad = 16.0;
    const minWidth = 120.0;
    final popupWidth = (scaledRect.width + 48).clamp(
      minWidth,
      screenWidth - hPad * 2,
    );
    var popupLeft = scaledRect.center.dx - popupWidth / 2;
    popupLeft = popupLeft.clamp(hPad, screenWidth - popupWidth - hPad);

    return Positioned(
      left: popupLeft,
      top: popupTop,
      width: popupWidth,
      child: _TextCard(text: block.text, maxWidth: popupWidth),
    );
  }
}

/// White card with blue border displaying the recognised text and speaker icon.
class _TextCard extends StatelessWidget {
  const _TextCard({required this.text, required this.maxWidth});

  final String text;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColorsPalette.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColorsPalette.blue700, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColorsPalette.black.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: .min,
          children: [
            Flexible(
              child: Text(
                text,
                style: AppTypography.semiBold.copyWith(
                  fontSize: 16,
                  color: AppColorsPalette.black,
                ),
                maxLines: 3,
                overflow: .ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.volume_up_rounded,
              color: AppColorsPalette.blue700,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
