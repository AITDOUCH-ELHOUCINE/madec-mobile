import 'package:flutter/material.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

/// Add-to-cart bar on product cards; disabled when plafond is exhausted.
class ProductAddBar extends StatelessWidget {
  const ProductAddBar({required this.onTap, super.key});

  final VoidCallback onTap;

  static const _disabledBg = Color(0xFFE4EFF6);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ListenableBuilder(
      listenable: CartService.instance.plafondRemainingNotifier,
      builder: (context, _) {
        final blocked = CartService.instance.isPlafondBlocked;

        return GestureDetector(
          onTap: blocked ? null : onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: blocked ? _disabledBg : const Color(0xFFE8F3FB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: blocked
                ? const SizedBox(width: 16, height: 16)
                : const Icon(
                    Icons.add,
                    color: AppColors.primary,
                    size: 20,
                  ),
          ),
        );
      },
    );
  }
}
