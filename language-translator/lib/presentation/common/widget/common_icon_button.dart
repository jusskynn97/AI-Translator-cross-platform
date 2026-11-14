import 'package:flutter/material.dart';

class CommonIconButton extends StatelessWidget {
  const CommonIconButton({
    super.key,
    required this.asset,
    required this.onTap,
    this.width = 20,
    this.height = 20,
    this.rippleSize = 16,
    this.padding = const .all(8),
    this.tooltip,
  });

  final String asset;
  final VoidCallback onTap;
  final double width;
  final double height;
  final double rippleSize;
  final EdgeInsets padding;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: rippleSize,
          height: rippleSize,
          child: Center(
            child: Image.asset(asset, width: width, height: height),
          ),
        ),
      ),
    );
  }
}
