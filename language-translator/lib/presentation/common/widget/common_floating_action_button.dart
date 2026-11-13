import 'dart:ui';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/material.dart';

class CommonFloatingActionButton extends StatelessWidget {
  const CommonFloatingActionButton({
    super.key,
    required this.onPressed,
    this.label = 'New',
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppColorsPalette.black.withValues(alpha: 0.1),
            blurRadius: 15,
            spreadRadius: -3,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColorsPalette.black.withValues(alpha: 0.1),
            blurRadius: 6,
            spreadRadius: -4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColorsPalette.blue50,
              borderRadius: borderRadius,
              border: Border.all(
                color: AppColorsPalette.white.withValues(alpha: 0.8),
                width: 1.2,
              ),
            ),
            child: Material(
              color: AppColorsPalette.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: borderRadius,
                splashColor: AppColorsPalette.blue50.withValues(alpha: 0.3),
                highlightColor: AppColorsPalette.transparent,
                child: Padding(
                  padding: const .symmetric(horizontal: 8, vertical: 12),
                  child: Row(
                    mainAxisSize: .min,
                    crossAxisAlignment: .center,
                    children: [
                      Image.asset(AssetConstant.icon.plus, height: 14),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: AppTypography.semiBold.copyWith(
                          fontSize: 12,
                          height: 20 / 12,
                          color: AppColorsPalette.blue800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
