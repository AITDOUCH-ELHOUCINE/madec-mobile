import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

/// Shared product detail UI (bottom sheet + full page).
class ProductDetailContent extends StatefulWidget {
  const ProductDetailContent({
    required this.product,
    required this.onAddToCart,
    this.showCloseButton = false,
    this.onClose,
    super.key,
  });

  final MockProduct product;
  final ValueChanged<int> onAddToCart;
  final bool showCloseButton;
  final VoidCallback? onClose;

  @override
  State<ProductDetailContent> createState() => _ProductDetailContentState();
}

class _ProductDetailContentState extends State<ProductDetailContent> {
  int _quantity = 1;

  double? _discountAmountDh() {
    final base = widget.product.basePrice;
    final price = widget.product.price;
    if (base != null && base > price) return base - price;
    if (base != null && widget.product.discountRate > 0) {
      return base * widget.product.discountRate / 100;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalPrice = widget.product.price * _quantity;
    final discount = _discountAmountDh();
    final basePrice = widget.product.basePrice;

    return ListenableBuilder(
      listenable: CartService.instance.plafondRemainingNotifier,
      builder: (context, _) {
        final blocked = CartService.instance.isPlafondBlocked;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showCloseButton)
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: widget.onClose ?? () => Navigator.pop(context),
                  child: Icon(Icons.close, color: colors.textPrimary, size: 24),
                ),
              ),
            if (widget.showCloseButton) const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 250,
              padding: const EdgeInsets.symmetric(horizontal: 43, vertical: 27),
              decoration: BoxDecoration(
                color: ProductImageProvider.imageBackground,
                borderRadius: BorderRadius.circular(6),
              ),
              child: ProductThumbnail(
                imagePath: widget.product.image,
                width: double.infinity,
                height: 196,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: ProductImageProvider.imageBackground,
              ),
            ),
            const SizedBox(height: 24),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                if (discount != null && discount > 0 && basePrice != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${PriceFormat.dh(basePrice)} (-${PriceFormat.amount(discount)} DH)',
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.lineThrough,
                      letterSpacing: 0.07,
                    ),
                  ),
                ],
              ],
            ),
            if ((widget.product.description ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                widget.product.description!.trim(),
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 14,
                  fontFamily: 'Inter',
                  height: 1.5,
                ),
              ),
            ],
            if (widget.product.contenance.trim().isNotEmpty) ...[
              const SizedBox(height: 32),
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            const SizedBox(height: 32),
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
                GestureDetector(
                  onTap: () {
                    if (_quantity > 1) setState(() => _quantity--);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.remove,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 41,
                  child: Text(
                    '$_quantity',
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
                GestureDetector(
                  onTap: blocked ? null : () => setState(() => _quantity++),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: blocked
                          ? const Color(0xFFE4EFF6)
                          : AppColors.primary,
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
            GestureDetector(
              onTap: blocked ? null : () => widget.onAddToCart(_quantity),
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/shopping-cart-01.svg',
                            width: 20,
                            height: 20,
                          ),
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
        );
      },
    );
  }
}
