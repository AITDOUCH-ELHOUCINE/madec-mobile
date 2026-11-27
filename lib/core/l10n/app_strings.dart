import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:my_madec/core/l10n/app_locale.dart';

/// MOB-19 — i18n-ready string loader (fr active, ar + RTL for V2).
class AppStrings {
  AppStrings._(this._strings, this.locale);

  static AppStrings? _instance;
  static Locale currentLocale = AppLocale.defaultLocale;

  final Map<String, String> _strings;
  final Locale locale;

  static Future<AppStrings> load({Locale locale = AppLocale.defaultLocale}) async {
    final code = locale.languageCode;
    final path = 'assets/translations/$code.json';
    Map<String, String> strings;
    try {
      final raw = await rootBundle.loadString(path);
      final map = json.decode(raw) as Map<String, dynamic>;
      strings = map.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      final raw = await rootBundle.loadString('assets/translations/fr.json');
      final map = json.decode(raw) as Map<String, dynamic>;
      strings = map.map((k, v) => MapEntry(k, v.toString()));
      locale = AppLocale.defaultLocale;
    }
    currentLocale = locale;
    _instance = AppStrings._(strings, locale);
    return _instance!;
  }

  static AppStrings get I {
    assert(_instance != null, 'Call AppStrings.load() before using strings');
    return _instance!;
  }

  String get(String key, {Map<String, String>? params, String? fallback}) {
    var value = _strings[key] ?? fallback ?? key;
    if (params != null) {
      for (final entry in params.entries) {
        value = value.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return value;
  }

  String orderStatusLabel(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return get('order_status_pending');
      case 'validated':
        return get('order_status_validated');
      case 'processing':
        return get('order_status_processing');
      case 'ready':
        return get('order_status_ready');
      case 'delivered':
        return get('order_status_delivered');
      case 'cancelled':
      case 'canceled':
        return get('order_status_cancelled');
      default:
        return status;
    }
  }
}

class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    required this.strings,
    required super.child,
    super.key,
  });

  final AppStrings strings;

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.I;
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      strings != oldWidget.strings;
}
