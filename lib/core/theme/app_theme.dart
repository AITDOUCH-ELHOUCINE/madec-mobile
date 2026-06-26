import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

class AppTheme {
  static ThemeData light() => _build(
        brightness: Brightness.light,
        extension: AppThemeExtension.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          error: AppColors.error,
          onSurface: AppColors.textPrimary,
        ),
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        extension: AppThemeExtension.dark,
        colorScheme: ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppThemeExtension.dark.surfaceVariant,
          surface: AppThemeExtension.dark.surface,
          error: AppColors.error,
          onSurface: AppThemeExtension.dark.textPrimary,
        ),
      );

  static ThemeData _build({
    required Brightness brightness,
    required AppThemeExtension extension,
    required ColorScheme colorScheme,
  }) {
    final isDark = brightness == Brightness.dark;
    final textTheme = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ).apply(
      bodyColor: extension.textPrimary,
      displayColor: extension.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: extension.background,
      colorScheme: colorScheme,
      extensions: [extension],
      textTheme: textTheme,
      cardColor: extension.surface,
      dividerColor: extension.border,
      appBarTheme: AppBarTheme(
        backgroundColor: extension.background,
        foregroundColor: extension.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return extension.textMuted;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return extension.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary.withValues(alpha: 0.4);
          }
          return extension.border;
        }),
      ),
    );
  }
}
