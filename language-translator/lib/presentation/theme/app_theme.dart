import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';

/// [ThemeData] for this application
abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColorsPalette.blue700,
        selectionColor: AppColorsPalette.blue700.withValues(alpha: 0.2),
        selectionHandleColor: AppColorsPalette.blue700,
      ),
      appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
      scaffoldBackgroundColor: AppColorsPalette.gray50,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColorsPalette.blue400,
      ),
    );
  }
}
