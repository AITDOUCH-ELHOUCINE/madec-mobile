import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_radius.dart';

/// Header pill: `dépensé / restant` (same as FE plafond).
class CartLimitPill extends StatelessWidget {
  const CartLimitPill({
    required this.spent,
    required this.remaining,
    required this.exceeded,
    this.icon = Icons.shopping_cart_outlined,
    this.onTap,
    super.key,
  });

  /// Dépensé ce mois (`spent_this_month`).
  final double spent;

  /// Solde restant (`remaining`). Null = unlimited.
  final double? remaining;
  final bool exceeded;
  final IconData icon;
  final VoidCallback? onTap;

  /// Plain "1 234,56 DH" without nested Unicode isolates (safe in RTL header).
  static String _dh(double value) =>
      '${PriceFormat.amount(value)} DH';

  @override
  Widget build(BuildContext context) {
    final showRemaining = remaining != null;
    final label = showRemaining
        ? '${_dh(spent)} / ${_dh(remaining!)}'
        : _dh(spent);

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
            size: 20,
            color: exceeded ? Colors.red.shade700 : Colors.white,
          ),
          const SizedBox(width: 6),
          PriceFormat.text(
            label,
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: TextStyle(
              color: exceeded ? Colors.red.shade700 : Colors.white,
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: 0.05,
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
