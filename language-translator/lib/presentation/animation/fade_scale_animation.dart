import 'package:flutter/material.dart';

class FadeScaleAnimation extends StatefulWidget {
  const FadeScaleAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.beginScale = 0.88,
    this.endScale = 1.0,
    this.fadeCurve = Curves.easeOut,
    this.scaleCurve = Curves.easeOutCubic,
    this.onCompleted,
  });

  final Widget child;
  final Duration duration;
  final double beginScale;
  final double endScale;
  final Curve fadeCurve;
  final Curve scaleCurve;
  final VoidCallback? onCompleted;

  @override
  State<FadeScaleAnimation> createState() => _FadeScaleAnimationState();
}

class _FadeScaleAnimationState extends State<FadeScaleAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.fadeCurve));

    _scaleAnimation = Tween<double>(
      begin: widget.beginScale,
      end: widget.endScale,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.scaleCurve));

    _controller.addStatusListener((status) {
      if (status == .completed) {
        widget.onCompleted?.call();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
      ),
    );
  }
}
