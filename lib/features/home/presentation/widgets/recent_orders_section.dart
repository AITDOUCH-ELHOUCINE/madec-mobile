import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/orders/presentation/reorder.dart';
import 'package:intl/intl.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/home/presentation/widgets/home_section_header.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

/// Figma Frame427319161 — « Dernières commandes » carousel.
class RecentOrdersSection extends StatelessWidget {
  const RecentOrdersSection({super.key, this.orders = const []});

  final List<OrderEntity> orders;

  /// 269 contenu + 16×2 padding.
  static const _cardWidth = 301.0;
  /// 32 padding + 71 thumbs + 10 + 28 date row + 16 + 36 bouton ≈ 199.
  static const _cardHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.s.get('home_recent_orders'),
          onSeeAll: () => context.push('/profile/orders'),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 32),
          child: SizedBox(
            height: _cardHeight,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: _cardWidth,
                  child: _RecentOrderCard(order: orders[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({required this.order});

  final OrderEntity order;

  static final DateFormat _dateFormat = DateFormat('dd/MM/yy');

  @override
  Widget build(BuildContext context) {
    final created = order.createdAt;
    final dateText = created == null ? '--/--/--' : _dateFormat.format(created);
    final previewLines = order.lines.take(2).toList();
    final totalLines = order.lineCount ?? order.lines.length;
    final extraCount = (totalLines - previewLines.length).clamp(0, 999);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (var i = 0; i < previewLines.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    _OrderPreviewThumb(imagePath: previewLines[i].imagePath),
                  ],
                  if (extraCount > 0) ...[
                    const SizedBox(width: 10),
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
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: PriceFormat.dhText(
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
                  ),
                  const SizedBox(width: 5),
                  SvgPicture.asset(
                    'assets/icons/calendar-03.svg',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateText,
                    style: const TextStyle(
                      color: Color(0xFFB2BBC1),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      height: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: CartService.instance.plafondRemainingNotifier,
            builder: (context, _) {
              final blocked = CartService.instance.isPlafondBlocked;
              return Material(
                color: blocked
                    ? const Color(0xFFFFC9CF)
                    : AppColors.secondary,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: blocked
                      ? null
                      : () => reorderToCart(context, order.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 11,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      context.s.get('order_reorder'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: blocked
                            ? const Color(0xFFEB001B)
                            : AppColors.primary,
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                        letterSpacing: -0.30,
                      ),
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

class _OrderPreviewThumb extends StatelessWidget {
  const _OrderPreviewThumb({this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return ProductThumbnail(
      imagePath: imagePath,
      width: 71,
      height: 71,
      borderRadius: BorderRadius.circular(6),
    );
  }
}
