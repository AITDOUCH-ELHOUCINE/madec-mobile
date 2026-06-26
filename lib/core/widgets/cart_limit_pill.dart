import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_radius.dart';

/// Pill showing cart total vs monthly plafond (e.g. header or cart page).
class CartLimitPill extends StatelessWidget {
  const CartLimitPill({
    required this.total,
    required this.plafondMensuel,
    required this.exceeded,
    this.icon = Icons.shopping_cart_outlined,
    this.onTap,
    super.key,
  });

  final double total;
  final double? plafondMensuel;
  final bool exceeded;
  final IconData icon;
  final VoidCallback? onTap;

  static String formatDh(double value) => PriceFormat.dh(value);

  @override
  Widget build(BuildContext context) {
    final limit = plafondMensuel;
    final showLimit = limit != null && limit > 0;

    final child = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: exceeded ? null : AppColors.primaryGradient,
        color: exceeded ? const Color(0xFFFFEBEE) : null,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: exceeded
            ? Border.all(color: Colors.red.shade400, width: 1.2)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: exceeded ? Colors.red.shade700 : Colors.white,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: PriceFormat.text(
                showLimit
                    ? '${formatDh(total)} / ${formatDh(limit)}'
                    : formatDh(total),
                style: TextStyle(
                  color: exceeded ? Colors.red.shade700 : Colors.white,
                  fontSize: 13,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: 0.05,
                ),
              ),
            ),
          ),
        ],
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
