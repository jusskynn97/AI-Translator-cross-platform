import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class LinearProgressAnimation extends StatefulWidget {
  const LinearProgressAnimation({
    super.key,
    required this.duration,
    this.width = 130,
    this.height = 4,
    this.trackColor,
    this.progressColor = AppColorsPalette.white,
    this.borderRadius = 4,
    this.curve = Curves.easeInOutCubic,
    this.onCompleted,
  });

  final Duration duration;
  final double width;
  final double height;
  final Color? trackColor;
  final Color progressColor;
  final double borderRadius;
  final Curve curve;
  final VoidCallback? onCompleted;

  @override
  State<LinearProgressAnimation> createState() =>
      _LinearProgressAnimationState();
}

class _LinearProgressAnimationState extends State<LinearProgressAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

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
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color:
              widget.trackColor ??
              AppColorsPalette.white.withValues(alpha: 0.25),
          borderRadius: .circular(widget.borderRadius),
        ),
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return FractionallySizedBox(
              alignment: .centerLeft,
              widthFactor: _animation.value.clamp(0.0, 1.0),
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: widget.progressColor,
              borderRadius: .circular(widget.borderRadius),
            ),
          ),
        ),
      ),
    );
  }
}
