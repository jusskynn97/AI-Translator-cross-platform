import 'dart:math' as math;
import 'package:flutter/material.dart';

class OrbitAnimation extends StatefulWidget {
  const OrbitAnimation({
    super.key,
    required this.child,
    required this.radius,
    required this.startAngle,
    this.duration = const Duration(seconds: 25),
  });

  final Widget child;
  final double radius;
  final double startAngle;
  final Duration duration;

  @override
  State<OrbitAnimation> createState() => _OrbitAnimationState();
}

class _OrbitAnimationState extends State<OrbitAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * 2 * math.pi + widget.startAngle;
        final x = widget.radius * math.cos(angle);
        final y = widget.radius * math.sin(angle);

        return Transform.translate(offset: Offset(x, y), child: child);
      },
      child: widget.child,
    );
  }
}
