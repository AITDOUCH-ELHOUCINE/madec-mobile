import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class ProductDetailBottomSheet extends StatefulWidget {
  final MockProduct product;

  const ProductDetailBottomSheet({super.key, required this.product});

  @override
  State<ProductDetailBottomSheet> createState() => _ProductDetailBottomSheetState();
}

class _ProductDetailBottomSheetState extends State<ProductDetailBottomSheet> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final double totalPrice = widget.product.price * quantity;

    return ListenableBuilder(
      listenable: CartService.instance.plafondRemainingNotifier,
      builder: (context, _) {
        final blocked = CartService.instance.isPlafondBlocked;

        return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      padding: const EdgeInsets.only(top: 40, left: 24, right: 24, bottom: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close Button
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close, color: colors.textPrimary, size: 24),
              ),
            ),
            const SizedBox(height: 10),

            // Image
            Container(
              width: double.infinity,
              height: 250,
              padding: const EdgeInsets.symmetric(horizontal: 43, vertical: 27),
              decoration: BoxDecoration(
                color: ProductImageProvider.imageBackground,
                borderRadius: BorderRadius.circular(6),
                image: DecorationImage(
                  image: ProductImageProvider.resolve(widget.product.image),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title & Price
            Text(
              widget.product.title.toUpperCase(),
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.20,
                letterSpacing: -0.40,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.product.brand,
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                height: 1.57,
              ),
            ),
            const SizedBox(height: 8),
            PriceFormat.dhText(
              widget.product.price,
              style: const TextStyle(
                color: Color(0xFF00578F),
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                letterSpacing: 0.10,
              ),
            ),
            const SizedBox(height: 32),

            // Contenance
            Text(
              context.s.get('common_capacity'),
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.86,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    border: Border.all(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.product.contenance,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.57,
                      letterSpacing: -0.40,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Quantity
            Text(
              context.s.get('common_quantity'),
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.86,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Minus button
                GestureDetector(
                  onTap: () {
                    if (quantity > 1) setState(() => quantity--);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.remove, color: AppColors.primary, size: 19),
                  ),
                ),
                const SizedBox(width: 12),
                // Number
                Container(
                  width: 41,
                  padding: const EdgeInsets.all(11),
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Plus button
                GestureDetector(
                  onTap: blocked ? null : () => setState(() => quantity++),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: blocked ? const Color(0xFFE4EFF6) : AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.add,
                      color: blocked ? Colors.transparent : Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Add to Cart Button
            GestureDetector(
              onTap: blocked ? null : () => Navigator.pop(context, quantity),
              child: Container(
                width: double.infinity,
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: ShapeDecoration(
                  gradient: blocked
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFF00578F), Color(0xFF40BEEE)],
                          transform: GradientRotation(2.49582),
                        ),
                  color: blocked ? const Color(0xFFB5B5B5) : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: Text(
                        context.s.get('common_add_to_cart'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 16),
                          const SizedBox(width: 6),
                          PriceFormat.text(
                            PriceFormat.dh(totalPrice),
                            style: const TextStyle(
                              color: Color(0xFF00578F),
                              fontSize: 14,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }
}
