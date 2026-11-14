import 'package:flutter/material.dart';

class ClickableText extends StatefulWidget {
  const ClickableText({
    super.key,
    required this.text,
    required this.onTap,
    this.style,
    this.hitPadding = .zero,
  });

  final String text;
  final TextStyle? style;
  final VoidCallback onTap;

  final EdgeInsetsGeometry hitPadding;

  @override
  State<ClickableText> createState() => _ClickableTextState();
}

class _ClickableTextState extends State<ClickableText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      value: 1.0,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.reverse().then((_) {
      if (mounted) {
        _controller.forward();
      }
    });
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: .translucent,
      onTap: _handleTap,
      child: Padding(
        padding: widget.hitPadding,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Text(widget.text, style: widget.style),
          ),
        ),
      ),
    );
  }
}
