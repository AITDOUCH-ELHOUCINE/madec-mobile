import 'package:flutter/material.dart';

/// Moroccan dirham — number first, then DH; stable in Arabic RTL layouts.
abstract final class PriceFormat {
  static const _lri = '\u2066';
  static const _pdi = '\u2069';

  static String amount(double value, {int decimals = 2}) =>
      value.toStringAsFixed(decimals).replaceAll('.', ',');

  /// e.g. "100,50 DH" (never visually flipped to "DH 100,50" in RTL).
  static String dh(double value, {int decimals = 2}) {
    final n = amount(value, decimals: decimals);
    return '$_lri$n DH$_pdi';
  }

  static Widget text(
    String value, {
    Key? key,
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return Text(
      value,
      key: key,
      style: style,
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  static Widget dhText(
    double value, {
    int decimals = 2,
    Key? key,
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return text(
      dh(value, decimals: decimals),
      key: key,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
