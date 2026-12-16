import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/orders/presentation/reorder.dart';
import 'package:intl/intl.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

class OrderHistoryCard extends StatelessWidget {
  const OrderHistoryCard({required this.order, required this.strings, super.key});

  final OrderEntity order;
  final AppStrings strings;

  static final DateFormat _dateFormat = DateFormat("dd/MM/yy 'à' HH'H'mm");

  @override
  Widget build(BuildContext context) {
    final previewLines = order.lines.take(3).toList();
    final totalLines = order.lineCount ?? order.lines.length;
    final extraCount = (totalLines - previewLines.length).clamp(0, 999);
    final isActive = order.isActive;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (previewLines.isNotEmpty || extraCount > 0)
                Row(
                  children: [
                    for (final line in previewLines) ...[
                      _ProductPreview(imagePath: line.imagePath),
                      const SizedBox(width: 10),
                    ],
                    if (extraCount > 0)
                      Text(
                        '+$extraCount',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  PriceFormat.dhText(
                    order.total,
                    style: const TextStyle(
                      color: Color(0xFF181725),
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.13,
                      letterSpacing: 0.10,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _StatusPill(
                        status: order.status,
                        label: strings.orderStatusLabel(order.status),
                      ),
                    ),
                  ),
                ],
              ),
              if (order.createdAt != null) ...[
                const SizedBox(height: 8),
                _OrderDate(
                  dateText: _dateFormat.format(order.createdAt!.toLocal()),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: CartService.instance.plafondRemainingNotifier,
            builder: (context, _) {
              final blocked = !isActive && CartService.instance.isPlafondBlocked;
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: blocked
                      ? null
                      : isActive
                          ? () => context.push('/profile/orders/${order.id}')
                          : () => reorderToCart(context, order.id),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: blocked
                        ? const Color(0xFFFFC9CF)
                        : AppColors.primary,
                    foregroundColor:
                        blocked ? const Color(0xFFEB001B) : Colors.white,
                    disabledBackgroundColor: const Color(0xFFFFC9CF),
                    disabledForegroundColor: const Color(0xFFEB001B),
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    isActive
                        ? strings.get('order_track')
                        : strings.get('order_reorder'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return ProductThumbnail(
      imagePath: imagePath,
      width: 71,
      height: 71,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cancelled = status.toLowerCase() == 'cancelled' ||
        status.toLowerCase() == 'canceled';
    final bg = cancelled ? const Color(0xFFFFE5E8) : const Color(0xFFE8F3FB);
    final fg = cancelled ? const Color(0xFFEB001B) : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(29),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          height: 2.33,
        ),
      ),
    );
  }
}

class _OrderDate extends StatelessWidget {
  const _OrderDate({required this.dateText});

  final String dateText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.calendar_month_outlined,
          color: Color(0xFF626262),
          size: 20,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            dateText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF626262),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
