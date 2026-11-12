import 'dart:math' as math;

import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class BottomNavBarCustomPainter extends CustomPainter {
  BottomNavBarCustomPainter({
    required this.color,
    required this.notchCenterX,
    required this.notchRadius,
    required this.notchSink,
    this.notchShoulderRadius = 32,
    this.cornerRadius = 32,
  });

  final Color color;

  /// X position (in local coordinates) of the notch center
  final double notchCenterX;

  /// Radius of the recessed area (usually = Home button radius + bottom padding)
  final double notchRadius;

  /// The Home button is recessed into the navigation bar (while the rest of the bar sits above it)
  final double notchSink;

  /// The smoothness of the two curved shoulders transitioning into the recessed groove
  final double notchShoulderRadius;

  /// Corner radius of nav bar
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = .fill;

    final barPath = Path()
      ..addRRect(
        RRect.fromLTRBAndCorners(
          0,
          0,
          size.width,
          size.height,
          topLeft: .circular(cornerRadius),
          topRight: .circular(cornerRadius),
          bottomLeft: .circular(cornerRadius),
          bottomRight: .circular(cornerRadius),
        ),
      );

    final notchCutout = Path();
    final s = notchShoulderRadius;

    if (s <= 0.1) {
      final halfChord = math.sqrt(
        math.max(0.0, notchRadius * notchRadius - notchSink * notchSink),
      );
      final leftEdge = notchCenterX - halfChord;
      final rightEdge = notchCenterX + halfChord;

      notchCutout
        ..moveTo(leftEdge, 0)
        ..arcToPoint(
          Offset(rightEdge, 0),
          radius: .circular(notchRadius),
          clockwise: false,
          largeArc: notchSink > 0,
        )
        ..close();
    } else {
      final distSq =
          math.pow(s + notchRadius, 2) - math.pow(notchSink - s, 2) as double;
      final dx = math.sqrt(math.max(0.0, distSq));

      final xsLeft = notchCenterX - dx;
      final xsRight = notchCenterX + dx;
      final leftCenter = Offset(xsLeft, s);
      final cn = Offset(notchCenterX, notchSink);
      final dist = s + notchRadius;
      final ratio = s / dist;

      final p2Left = Offset(
        leftCenter.dx + (cn.dx - leftCenter.dx) * ratio,
        leftCenter.dy + (cn.dy - leftCenter.dy) * ratio,
      );
      final rightCenter = Offset(xsRight, s);
      final p2Right = Offset(
        rightCenter.dx + (cn.dx - rightCenter.dx) * ratio,
        rightCenter.dy + (cn.dy - rightCenter.dy) * ratio,
      );

      notchCutout
        ..moveTo(xsLeft, 0)
        ..arcToPoint(p2Left, radius: .circular(s), clockwise: true)
        ..arcToPoint(
          p2Right,
          radius: .circular(notchRadius),
          clockwise: false,
          largeArc: s < notchSink,
        )
        ..arcToPoint(Offset(xsRight, 0), radius: .circular(s), clockwise: true)
        ..close();
    }

    final path = Path.combine(.difference, barPath, notchCutout);

    final Paint shadowPaint = Paint()
      ..color = AppColorsPalette.black.withValues(alpha: 0.1)
      ..maskFilter = const .blur(.normal, 3);

    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BottomNavBarCustomPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.notchCenterX != notchCenterX ||
      oldDelegate.notchRadius != notchRadius ||
      oldDelegate.notchSink != notchSink ||
      oldDelegate.notchShoulderRadius != notchShoulderRadius ||
      oldDelegate.cornerRadius != cornerRadius;
}
