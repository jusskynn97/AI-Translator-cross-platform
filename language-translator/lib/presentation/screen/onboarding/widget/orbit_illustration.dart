import 'dart:math' as math;
import 'package:ai_language_translator/presentation/animation/orbit_animation.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class OrbitIllustration extends StatelessWidget {
  const OrbitIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    final double illustrationSize = context.lp(
      260,
      tablet: isLandscape ? 260 : 320,
      smallMobile: 220,
    );

    final double outerRadius = illustrationSize * 0.5;
    final double innerRadius = illustrationSize * 0.4;
    final double iconSize = illustrationSize * 0.15;

    return Stack(
      alignment: .center,
      children: [
        Image.asset(
          AssetConstant.image.centralOnboarding,
          width: illustrationSize,
          height: illustrationSize,
          fit: .contain,
        ),

        OrbitAnimation(
          radius: outerRadius,
          startAngle: -math.pi * 0.75,
          child: OrbitingIconItem(
            imagePath: AssetConstant.icon.mic,
            iconSize: iconSize,
          ),
        ),

        OrbitAnimation(
          radius: innerRadius,
          startAngle: -math.pi * 0.05,
          child: OrbitingIconItem(
            imagePath: AssetConstant.icon.conversation,
            iconSize: iconSize,
          ),
        ),

        OrbitAnimation(
          radius: outerRadius,
          startAngle: math.pi * 0.25,
          child: OrbitingIconItem(
            imagePath: AssetConstant.icon.translateCircle,
            iconSize: iconSize,
          ),
        ),
      ],
    );
  }
}

class OrbitingIconItem extends StatelessWidget {
  const OrbitingIconItem({
    super.key,
    required this.imagePath,
    required this.iconSize,
  });

  final String imagePath;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: iconSize,
      decoration: BoxDecoration(
        shape: .circle,
        boxShadow: [
          BoxShadow(
            color: AppColorsPalette.black.withValues(alpha: 0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Image.asset(imagePath, fit: .contain),
    );
  }
}
