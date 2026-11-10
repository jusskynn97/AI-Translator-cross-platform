import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';

/// [ThemeData] for this application
abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColorsPalette.gray50,
    );
  }
}
