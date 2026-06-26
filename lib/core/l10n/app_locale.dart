import 'package:flutter/material.dart';

/// Supported app locales (MOB-19 — Arabic V2 with RTL).
abstract final class AppLocale {
  static const fr = Locale('fr');
  static const ar = Locale('ar');

  static const supported = [fr, ar];
  static const defaultLocale = fr;

  static bool isRtl(Locale locale) => locale.languageCode == 'ar';

  static TextDirection textDirection(Locale locale) =>
      isRtl(locale) ? TextDirection.rtl : TextDirection.ltr;

  static String label(Locale locale) => switch (locale.languageCode) {
        'ar' => 'العربية',
        _ => 'Français',
      };

  static IconData forwardChevron(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
          ? Icons.chevron_left
          : Icons.chevron_right;
}
