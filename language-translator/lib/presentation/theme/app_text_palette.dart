import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';

abstract final class AppTypography {
  // Font families
  static const String inter = 'Inter';

  static const TextStyle regular = _AppTextStyle(
    fontFamily: inter,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle medium = _AppTextStyle(
    fontFamily: inter,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle semiBold = _AppTextStyle(
    fontFamily: inter,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bold = _AppTextStyle(
    fontFamily: inter,
    fontWeight: FontWeight.w700,
  );
}

class _AppTextStyle extends TextStyle {
  const _AppTextStyle({required super.fontFamily, required super.fontWeight})
    : super(inherit: true, color: AppColorsPalette.black, height: 1);
}
