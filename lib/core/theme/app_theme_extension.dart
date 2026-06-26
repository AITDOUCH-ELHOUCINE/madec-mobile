import 'package:flutter/material.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.navActiveBackground,
    required this.cardShadow,
    required this.iconButtonBackground,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color navActiveBackground;
  final Color cardShadow;
  final Color iconButtonBackground;

  static const light = AppThemeExtension(
    background: Color(0xFFF8F8F8),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE4EFF6),
    border: Color(0xFFEFF1F5),
    textPrimary: Color(0xFF181725),
    textSecondary: Color(0xFF7C7C7C),
    textMuted: Color(0xFF979797),
    navActiveBackground: Color(0xFFE8F3FB),
    cardShadow: Color(0x0A000000),
    iconButtonBackground: Color(0xFFFFFFFF),
  );

  static const dark = AppThemeExtension(
    background: Color(0xFF0F1218),
    surface: Color(0xFF1A1F28),
    surfaceVariant: Color(0xFF243041),
    border: Color(0xFF2D3544),
    textPrimary: Color(0xFFF1F3F6),
    textSecondary: Color(0xFFB4BAC6),
    textMuted: Color(0xFF8B93A3),
    navActiveBackground: Color(0xFF1E3A52),
    cardShadow: Color(0x33000000),
    iconButtonBackground: Color(0xFF243041),
  );

  @override
  AppThemeExtension copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? navActiveBackground,
    Color? cardShadow,
    Color? iconButtonBackground,
  }) {
    return AppThemeExtension(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      navActiveBackground: navActiveBackground ?? this.navActiveBackground,
      cardShadow: cardShadow ?? this.cardShadow,
      iconButtonBackground: iconButtonBackground ?? this.iconButtonBackground,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      navActiveBackground:
          Color.lerp(navActiveBackground, other.navActiveBackground, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      iconButtonBackground:
          Color.lerp(iconButtonBackground, other.iconButtonBackground, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get appColors =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;
}
