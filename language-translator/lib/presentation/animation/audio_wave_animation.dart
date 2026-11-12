import 'dart:math' as math;
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class AudioWaveAnimation extends StatefulWidget {
  const AudioWaveAnimation({
    super.key,
    required this.width,
    required this.heigh,
    this.isAnimating = true,
  });

  final double width;
  final double heigh;
  final bool isAnimating;

  @override
  State<AudioWaveAnimation> createState() => _AudioWaveAnimationState();
}

class _AudioWaveAnimationState extends State<AudioWaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    if (widget.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(AudioWaveAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isAnimating && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 10),
      alignment: .center,
      child: CustomPaint(
        size: Size(widget.width, widget.heigh),
        painter: _WavePainter(
          animation: _controller,
          barWaveWidth: context.lp(8, tablet: 10),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.animation, required this.barWaveWidth})
    : super(repaint: animation);
  final Animation<double> animation;
  final double barWaveWidth;

  final Paint _paint = Paint()..style = .fill;

  Color _getNormalizedColor(double normFactor) {
    if (normFactor >= 0.88) {
      return AppColorsPalette.slate900;
    } else if (normFactor >= 0.65) {
      return AppColorsPalette.blue800;
    } else if (normFactor >= 0.38) {
      return AppColorsPalette.gray850;
    } else {
      return AppColorsPalette.lavender300;
    }
  }

  double _calculateBaseHeightFactor(double t) {
    final double wave1 = math.exp(-math.pow((t - 0.28) / 0.14, 2));
    final double wave2 = math.exp(-math.pow((t - 0.72) / 0.14, 2));

    final double combined = math.max(wave1, wave2);
    return (0.25 + combined * 0.52).clamp(0.25, 0.80);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    final double barWidth = barWaveWidth;
    const double barSpacing = 6.0;
    final double step = barWidth + barSpacing;

    final int barCount = (width + barSpacing) ~/ step;
    if (barCount <= 0) return;

    final double totalContentWidth =
        (barCount * barWidth) + ((barCount - 1) * barSpacing);
    final double startX = (width - totalContentWidth) / 2;

    final List<double> baseFactors = List.generate(barCount, (i) {
      final double t = barCount > 1 ? i / (barCount - 1) : 0.5;
      return _calculateBaseHeightFactor(t);
    });

    double minF = baseFactors.first;
    double maxF = baseFactors.first;
    for (final f in baseFactors) {
      if (f < minF) minF = f;
      if (f > maxF) maxF = f;
    }
    final double rangeF = (maxF - minF) == 0 ? 1.0 : (maxF - minF);

    for (int i = 0; i < barCount; i++) {
      final double t = barCount > 1 ? i / (barCount - 1) : 0.5;
      final double baseHeightFactor = baseFactors[i];

      final double normalizedFactor = (baseHeightFactor - minF) / rangeF;
      _paint.color = _getNormalizedColor(normalizedFactor);

      final double phaseShift = t * math.pi * 4;

      final double waveFactor =
          1.0 + math.sin(animation.value * 2 * math.pi + phaseShift) * 0.35;

      final double calculatedHeight = (height * baseHeightFactor * waveFactor)
          .clamp(height * 0.1, height);

      final double left = startX + (i * step);
      final double top = (height - calculatedHeight) / 2;
      final double right = left + barWidth;
      final double bottom = top + calculatedHeight;

      final Rect barRect = .fromLTRB(left, top, right, bottom);
      final RRect roundedRect = .fromRectAndRadius(
        barRect,
        const .circular(9999),
      );

      canvas.drawRRect(roundedRect, _paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.barWaveWidth != barWaveWidth;
  }
}
