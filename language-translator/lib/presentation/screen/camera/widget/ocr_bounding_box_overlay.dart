import 'package:ai_language_translator/domain/model/ocr_text_block.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Overlay that draws OCR bounding boxes on top of the camera preview.
///
/// Uses [ValueListenableBuilder] on [CameraViewModel.ocrBlocks] so updates are
/// localised to this widget only — no Bloc state emission on every frame.
/// A [RepaintBoundary] ensures the rest of the widget tree is unaffected.
///
/// Coordinate mapping uses Camerawesome's [AnalysisPreview.convertFromImage]
/// which correctly handles crop rect, scale, and Android flip/mirror.
class OcrBoundingBoxOverlay extends StatelessWidget {
  const OcrBoundingBoxOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<CameraViewModel>();

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final previewSize = Size(constraints.maxWidth, constraints.maxHeight);

          return BlocSelector<CameraViewModel, CameraState, OcrTextBlock?>(
            selector: (state) => state.selectedBlock,
            builder: (context, selectedBlock) {
              return ValueListenableBuilder<List<OcrTextBlock>>(
                valueListenable: viewModel.ocrBlocks,
                builder: (context, blocks, _) {
                  return ValueListenableBuilder<awesome.AnalysisImage?>(
                    valueListenable: viewModel.lastAnalysisImage,
                    builder: (context, analysisImage, _) {
                      return ValueListenableBuilder<awesome.AnalysisPreview?>(
                        valueListenable: viewModel.analysisPreview,
                        builder: (context, preview, _) {
                          if (blocks.isEmpty ||
                              analysisImage == null ||
                              preview == null) {
                            return const SizedBox.shrink();
                          }

                          return Stack(
                            children: [
                              // 1. Transparent background tap target to dismiss selection when tapping outside
                              if (selectedBlock != null)
                                Positioned.fill(
                                  child: GestureDetector(
                                    behavior: .opaque,
                                    onTap: () {
                                      debugPrint(
                                        '[OcrBoundingBoxOverlay] Tap outside detected, dismissing overlay',
                                      );
                                      viewModel.add(
                                        const CameraOcrOverlayDismissed(),
                                      );
                                    },
                                    child: const ColoredBox(
                                      color: AppColorsPalette.transparent,
                                    ),
                                  ),
                                ),

                              // 2. CustomPaint draws the filled + bordered polygons
                              CustomPaint(
                                size: previewSize,
                                painter: _OcrBoundingBoxPainter(
                                  blocks: blocks,
                                  selectedBlock: selectedBlock,
                                  analysisImage: analysisImage,
                                  preview: preview,
                                ),
                              ),

                              // 3. Transparent hit-test areas for each block
                              ..._buildTapTargets(
                                context: context,
                                blocks: blocks,
                                analysisImage: analysisImage,
                                preview: preview,
                                viewModel: viewModel,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// Builds transparent [GestureDetector] areas aligned with each translated block.
  List<Widget> _buildTapTargets({
    required BuildContext context,
    required List<OcrTextBlock> blocks,
    required awesome.AnalysisImage analysisImage,
    required awesome.AnalysisPreview preview,
    required CameraViewModel viewModel,
  }) {
    return blocks.map((block) {
      final scaled = _getTranslatedRect(
        block: block,
        analysisImage: analysisImage,
        preview: preview,
      );

      // Expand tap area slightly for easier touch
      final tappable = scaled.inflate(8);

      return Positioned(
        left: tappable.left,
        top: tappable.top,
        width: tappable.width,
        height: tappable.height,
        child: GestureDetector(
          behavior: .opaque,
          onTap: () => viewModel.add(CameraOcrBlockTapped(block)),
          child: const SizedBox.expand(),
        ),
      );
    }).toList();
  }

  /// Converts a block's corner points (or bounding box fallback) to an axis-aligned
  /// [Rect] in canvas/screen coordinates using [AnalysisPreview.convertFromImage].
  static Rect _getTranslatedRect({
    required OcrTextBlock block,
    required awesome.AnalysisImage analysisImage,
    required awesome.AnalysisPreview preview,
  }) {
    final points = _getTranslatedPoints(
      block: block,
      analysisImage: analysisImage,
      preview: preview,
    );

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

  /// Converts a block's corner points to canvas [Offset]s using
  /// [AnalysisPreview.convertFromImage]. Falls back to bounding box if
  /// fewer than 4 corner points are available.
  static List<Offset> _getTranslatedPoints({
    required OcrTextBlock block,
    required awesome.AnalysisImage analysisImage,
    required awesome.AnalysisPreview preview,
  }) {
    if (block.cornerPoints.length >= 4) {
      return block.cornerPoints
          .map(
            (pt) => preview.convertFromImage(
              Offset(pt.x.toDouble(), pt.y.toDouble()),
              analysisImage,
            ),
          )
          .toList();
    }

    // Fallback: use bounding box corners
    final rect = block.boundingBox;
    return [
      preview.convertFromImage(Offset(rect.left, rect.top), analysisImage),
      preview.convertFromImage(Offset(rect.right, rect.top), analysisImage),
      preview.convertFromImage(Offset(rect.right, rect.bottom), analysisImage),
      preview.convertFromImage(Offset(rect.left, rect.bottom), analysisImage),
    ];
  }
}

/// [CustomPainter] that draws each OCR block as a rotated filled polygon or rectangle.
class _OcrBoundingBoxPainter extends CustomPainter {
  const _OcrBoundingBoxPainter({
    required this.blocks,
    required this.selectedBlock,
    required this.analysisImage,
    required this.preview,
  });

  static const _selectedBorderColor = AppColorsPalette.blue700;
  static final _selectedFillColor = AppColorsPalette.blue700.withValues(
    alpha: 0.25,
  );
  static const _selectedBorderWidth = 2.5;

  static const _unselectedBorderColor = AppColorsPalette.white;
  static final _unselectedFillColor = AppColorsPalette.white.withValues(
    alpha: 0.15,
  );
  static const _unselectedBorderWidth = 2.0;

  final List<OcrTextBlock> blocks;
  final OcrTextBlock? selectedBlock;
  final awesome.AnalysisImage analysisImage;
  final awesome.AnalysisPreview preview;

  @override
  void paint(Canvas canvas, Size size) {
    // On Android, the analysis image is NOT mirrored while the preview IS.
    // getCanvasTransformation() returns the flip/translate needed to reconcile
    // them. On iOS it returns null and this is a no-op.
    // This is the canonical pattern from the official camerawesome examples
    // (ai_analysis_faces.dart, barcode_preview_overlay.dart).
    final canvasTransformation = analysisImage.getCanvasTransformation(preview);
    if (canvasTransformation != null) {
      canvas.save();
      canvas.applyTransformation(canvasTransformation, size);
    }

    for (final block in blocks) {
      final isSelected =
          selectedBlock != null &&
          (block == selectedBlock ||
              (block.boundingBox == selectedBlock!.boundingBox &&
                  block.text == selectedBlock!.text));

      final fillPaint = Paint()
        ..style = .fill
        ..color = isSelected ? _selectedFillColor : _unselectedFillColor;

      final strokePaint = Paint()
        ..style = .stroke
        ..color = isSelected ? _selectedBorderColor : _unselectedBorderColor
        ..strokeWidth = isSelected
            ? _selectedBorderWidth
            : _unselectedBorderWidth
        ..strokeJoin = .round;

      final points = OcrBoundingBoxOverlay._getTranslatedPoints(
        block: block,
        analysisImage: analysisImage,
        preview: preview,
      );

      if (points.length >= 3) {
        final path = Path()
          ..moveTo(points[0].dx, points[0].dy)
          ..lineTo(points[1].dx, points[1].dy)
          ..lineTo(points[2].dx, points[2].dy)
          ..lineTo(points[3].dx, points[3].dy)
          ..close();

        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
      }
    }

    if (canvasTransformation != null) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_OcrBoundingBoxPainter old) =>
      old.blocks != blocks ||
      old.selectedBlock != selectedBlock ||
      old.analysisImage != analysisImage ||
      old.preview != preview;
}
