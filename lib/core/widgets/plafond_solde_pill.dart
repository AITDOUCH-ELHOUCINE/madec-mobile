import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_radius.dart';

/// Header pill shown when monthly plafond is exhausted (Figma: "Solde actuel 0 DH").
class PlafondSoldePill extends StatelessWidget {
  const PlafondSoldePill({required this.remaining, this.onTap, super.key});

  final double remaining;
  final VoidCallback? onTap;

  static const _bg = Color(0xFFFFC9CF);
  static const _fg = Color(0xFFEB001B);

  @override
  Widget build(BuildContext context) {
    final child = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.s.get('account_current_balance'),
              style: const TextStyle(
                color: _fg,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                height: 1.29,
                letterSpacing: 0.10,
              ),
            ),
            const SizedBox(width: 5),
            PriceFormat.text(
              PriceFormat.dh(remaining),
              style: const TextStyle(
                color: _fg,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                height: 1.29,
                letterSpacing: 0.10,
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return child;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: child,
      ),
    );
  }
}
