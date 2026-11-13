import 'dart:math' as math;
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class AnalyzingLoadingAnimation extends StatefulWidget {
  final double size;
  final Widget? centerChild;
  final List<Color> colors;
  final Duration duration;

  const AnalyzingLoadingAnimation({
    super.key,
    this.size = 180,
    this.centerChild,
    this.colors = const [AppColorsPalette.blue600, AppColorsPalette.indigo700],
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<AnalyzingLoadingAnimation> createState() =>
      _AnalyzingLoadingAnimationState();
}

class _AnalyzingLoadingAnimationState extends State<AnalyzingLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.centerChild != null) widget.centerChild!,

          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _SegmentedCirclePainter(
                    colors: widget.colors,
                    strokeWidth: 10,
                    segmentCount: 4,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SegmentedCirclePainter extends CustomPainter {
  final List<Color> colors;
  final double strokeWidth;
  final int segmentCount;

  _SegmentedCirclePainter({
    required this.colors,
    required this.strokeWidth,
    required this.segmentCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColorsPalette.gray250
      ..style = .stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final gradient = SweepGradient(
      colors: colors,
      startAngle: 0.0,
      endAngle: 2 * math.pi,
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = .stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = .round;
    const double totalAngle = 2 * math.pi;
    final double segmentAngle = totalAngle / segmentCount;
    const double sweepAngle = math.pi / 4;
    final double gapAngle = segmentAngle - sweepAngle;

    for (int i = 0; i < segmentCount; i++) {
      final startAngle = (i * segmentAngle) + (gapAngle / 2);
      canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedCirclePainter oldDelegate) => false;
}
