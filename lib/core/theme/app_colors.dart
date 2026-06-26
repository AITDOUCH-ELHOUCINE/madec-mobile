import 'package:flutter/material.dart';

class AppColors {
  // MADEC official tokens
  static const primary = Color(0xFF00578F);
  static const primaryLight = Color(0xFF40BEEE);
  static const secondary = Color(0xFFE4EFF6);
  static const background = Color(0xFFF8F8F8);
  static const icon = Color(0xFF00578F);
  static const error = Color(0xFFEB001B);

  // Official MADEC gradient: #00578F -> #40BEEE
  static const gradientStart = Color(0xFF00578F);
  static const gradientEnd = Color(0xFF40BEEE);

  // Neutral/supporting colors
  static const surface = Color(0xFFFFFFFF);
  static const success = Color(0xFF43A047);
  static const warning = Color(0xFFFB8C00);
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textMuted = Color(0xFF979797);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const textHint = Color(0xFFBDBDBD);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [gradientStart, gradientEnd],
  );
}
