import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocaleState {
  const AppLocaleState({
    required this.locale,
    required this.strings,
  });

  final Locale locale;
  final AppStrings strings;
}

class LocaleCubit extends Cubit<AppLocaleState> {
  LocaleCubit.withState(super.initialState);

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode == state.locale.languageCode) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, locale.languageCode);
    final strings = await AppStrings.load(locale: locale);
    emit(AppLocaleState(locale: locale, strings: strings));
  }

  static const _prefKey = 'app_locale';
}
