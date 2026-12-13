import 'dart:ui' as ui;
import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:flutter/material.dart';

class CameraOcrOverlayWidget extends StatelessWidget {
  const CameraOcrOverlayWidget({
    super.key,
    required this.ocrResult,
    required this.imageSize,
    this.fit = .cover,
  });

  final OcrTranslationResult? ocrResult;
  final ui.Size? imageSize;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (ocrResult == null || ocrResult!.blocks.isEmpty || imageSize == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _OcrOverlayPainter(
            blocks: ocrResult!.blocks,
            imageSize: imageSize!,
            fit: fit,
          ),
        );
      },
    );
  }
}

class _OcrOverlayPainter extends CustomPainter {
  _OcrOverlayPainter({
    required this.blocks,
    required this.imageSize,
    required this.fit,
  });

  final List<OcrTranslatedBlock> blocks;
  final ui.Size imageSize;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize.width == 0 || imageSize.height == 0) return;

    // Calculate scaling and offsets based on BoxFit
    double scaleX = size.width / imageSize.width;
    double scaleY = size.height / imageSize.height;
    double dx = 0.0;
    double dy = 0.0;

    if (fit == .cover) {
      final double scale = scaleX > scaleY ? scaleX : scaleY;
      scaleX = scale;
      scaleY = scale;
      dx = (size.width - imageSize.width * scale) / 2;
      dy = (size.height - imageSize.height * scale) / 2;
    } else if (fit == .contain) {
      final double scale = scaleX < scaleY ? scaleX : scaleY;
      scaleX = scale;
      scaleY = scale;
      dx = (size.width - imageSize.width * scale) / 2;
      dy = (size.height - imageSize.height * scale) / 2;
    }

    final bgPaint = Paint()
      ..color = AppColorsPalette.black.withValues(alpha: 0.75)
      ..style = .fill;

    final borderPaint = Paint()
      ..color = AppColorsPalette.blue600
      ..style = .stroke
      ..strokeWidth = 1.5;

    for (final block in blocks) {
      if (block.translatedText.trim().isEmpty) continue;

      // Map corner points to screen coordinates
      final List<Offset> screenPoints = block.cornerPoints.map((pt) {
        return Offset(dx + pt.dx * scaleX, dy + pt.dy * scaleY);
      }).toList();

      if (screenPoints.length < 4) continue;

      // Construct polygon path from corner points
      final Path path = Path()..moveTo(screenPoints[0].dx, screenPoints[0].dy);
      for (int i = 1; i < screenPoints.length; i++) {
        path.lineTo(screenPoints[i].dx, screenPoints[i].dy);
      }
      path.close();

      // Draw semi-opaque background over original text
      canvas.drawPath(path, bgPaint);

      // Draw polygon bounding border
      canvas.drawPath(path, borderPaint);

      // Calculate axis-aligned bounding box on screen for text layout
      double minX = screenPoints[0].dx;
      double maxX = screenPoints[0].dx;
      double minY = screenPoints[0].dy;
      double maxY = screenPoints[0].dy;

      for (int i = 1; i < screenPoints.length; i++) {
        if (screenPoints[i].dx < minX) minX = screenPoints[i].dx;
        if (screenPoints[i].dx > maxX) maxX = screenPoints[i].dx;
        if (screenPoints[i].dy < minY) minY = screenPoints[i].dy;
        if (screenPoints[i].dy > maxY) maxY = screenPoints[i].dy;
      }

      final Rect rect = .fromLTRB(minX, minY, maxX, maxY);
      final double boxWidth = rect.width.clamp(12.0, size.width);
      final double boxHeight = rect.height.clamp(12.0, size.height);

      _paintFittedText(
        canvas: canvas,
        text: block.translatedText,
        rect: .fromLTWH(rect.left, rect.top, boxWidth, boxHeight),
      );
    }
  }

  /// Calculates dynamic font size to fit text inside [rect] without overflow or ellipsis.
  void _paintFittedText({
    required Canvas canvas,
    required String text,
    required Rect rect,
  }) {
    const double padding = 2.0;
    final double maxW = rect.width - (padding * 2);
    final double maxH = rect.height - (padding * 2);

    if (maxW <= 0 || maxH <= 0) return;

    double minFontSize = 6.0;
    double maxFontSize = (maxH * 0.9).clamp(8.0, 36.0);
    double optimalFontSize = minFontSize;

    TextPainter bestPainter = TextPainter(
      textDirection: .ltr,
      textAlign: .center,
    );

    // Binary search for highest font size fitting within maxW and maxH
    for (int i = 0; i < 7; i++) {
      final double mid = (minFontSize + maxFontSize) / 2;
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: text,
          style: AppTypography.medium.copyWith(
            fontSize: mid,
            color: AppColorsPalette.white,
            height: 1.1,
          ),
        ),
        textDirection: .ltr,
        textAlign: .center,
      );

      painter.layout(maxWidth: maxW);

      if (painter.height <= maxH && painter.width <= maxW) {
        optimalFontSize = mid;
        bestPainter = painter;
        minFontSize = mid + 0.5;
      } else {
        maxFontSize = mid - 0.5;
      }
    }

    // Final layout with best optimal font size
    bestPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.semiBold.copyWith(
          fontSize: optimalFontSize,
          color: AppColorsPalette.white,
          height: 1.1,
        ),
      ),
      textDirection: .ltr,
      textAlign: .center,
    );
    bestPainter.layout(maxWidth: maxW);

    // Center text within bounding rect
    final double textDx = rect.left + (rect.width - bestPainter.width) / 2;
    final double textDy = rect.top + (rect.height - bestPainter.height) / 2;

    bestPainter.paint(canvas, Offset(textDx, textDy));
  }

  @override
  bool shouldRepaint(covariant _OcrOverlayPainter oldDelegate) {
    return oldDelegate.blocks != blocks ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.fit != fit;
  }
}
