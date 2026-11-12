import 'dart:async';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class RippleAnimation extends StatefulWidget {
  const RippleAnimation({
    required this.child,
    this.color = AppColorsPalette.blue700,
    this.delay = .zero,
    this.repeat = true,
    this.minRadius = 48,
    this.maxRadius = 140,
    this.ripplesCount = 3,
    this.strokeWidth = 1.5,
    this.duration = const Duration(milliseconds: 3000),
    super.key,
  });

  final Widget child;

  final Duration delay;

  final double minRadius;

  final double maxRadius;

  final Color color;

  final int ripplesCount;

  final double strokeWidth;

  final Duration duration;

  final bool repeat;

  @override
  RippleAnimationState createState() => RippleAnimationState();
}

class RippleAnimationState extends State<RippleAnimation>
    with TickerProviderStateMixin<RippleAnimation> {
  AnimationController? _controller;
  Timer? _timer;
  bool _isStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _timer = Timer(widget.delay, () {
      if (_controller != null && mounted) {
        setState(() => _isStarted = true);
        widget.repeat ? _controller!.repeat() : _controller!.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _isStarted
          ? CirclePainter(
              _controller,
              color: widget.color,
              minRadius: widget.minRadius,
              maxRadius: widget.maxRadius,
              wavesCount: widget.ripplesCount,
              strokeWidth: widget.strokeWidth,
            )
          : null,
      child: widget.child,
    );
  }
}

class CirclePainter extends CustomPainter {
  CirclePainter(
    this.animation, {
    required this.wavesCount,
    required this.color,
    required this.minRadius,
    required this.maxRadius,
    required this.strokeWidth,
  }) : super(repaint: animation);

  final Color color;
  final double minRadius;
  final double maxRadius;
  final int wavesCount;
  final double strokeWidth;
  final Animation<double>? animation;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(.zero);
    final double animValue = animation?.value ?? 0.0;

    for (int wave = 0; wave < wavesCount; wave++) {
      final double progress = (animValue + (wave / wavesCount)) % 1.0;

      final double radius = minRadius + (maxRadius - minRadius) * progress;

      final double opacity = (1.0 - progress).clamp(0.0, 1.0);

      final Paint paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = .stroke
        ..strokeWidth = strokeWidth;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(CirclePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.minRadius != minRadius ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.wavesCount != wavesCount ||
      oldDelegate.strokeWidth != strokeWidth;
}
