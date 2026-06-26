import 'package:flutter/widgets.dart';
import 'package:my_madec/core/l10n/app_strings.dart';

extension L10nBuildContext on BuildContext {
  AppStrings get s => AppStringsScope.of(this);
}
