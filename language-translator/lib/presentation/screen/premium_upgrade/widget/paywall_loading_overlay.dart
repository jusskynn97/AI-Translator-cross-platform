import 'dart:ui';

import 'package:flutter/material.dart';

class PaywallLoadingOverlay extends StatefulWidget {
  const PaywallLoadingOverlay({super.key});

  @override
  State<PaywallLoadingOverlay> createState() => _PaywallLoadingOverlayState();
}

class _PaywallLoadingOverlayState extends State<PaywallLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      child: Container(
        alignment: .center,
        color: Colors.black.withValues(alpha: 0.3),
        child: const Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}
