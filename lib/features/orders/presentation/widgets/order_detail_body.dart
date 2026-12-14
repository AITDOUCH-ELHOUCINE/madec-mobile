import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';

class OrderDetailBody extends StatelessWidget {
  const OrderDetailBody({
    required this.order,
    required this.lines,
    required this.strings,
    required this.onBack,
    super.key,
  });

  final OrderEntity order;
  final List<OrderLineEntity> lines;
  final AppStrings strings;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OrderDetailHeader(onBack: onBack),
                Transform.translate(
                  offset: const Offset(0, -120),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _OrderStatusCard(order: order, strings: strings),
                  ),
                ),
                // Scrolls with the lines: pinned at the bottom it left them
                // almost no room on a phone screen.
                Transform.translate(
                  offset: const Offset(0, -104),
                  child: Column(
                    children: [
                      _OrderLinesSection(lines: lines, strings: strings),
                      _PaymentDetailsCard(order: order, strings: strings),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderDetailHeader extends StatelessWidget {
  const _OrderDetailHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 284,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_suive_commande.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8F8).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(48),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusCard extends StatelessWidget {
  const _OrderStatusCard({
    required this.order,
    required this.strings,
  });

  final OrderEntity order;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final filledSteps = _filledSteps(order.status);
    final dateText = _formatOrderDate(context, order.createdAt);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x23000000),
            blurRadius: 20,
            offset: Offset(-6, 11.60),
          ),
          BoxShadow(
            color: Color(0x23000000),
            blurRadius: 6,
            offset: Offset(0, 4.80),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _statusTitle(strings, order.status),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 32),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${strings.get('order_number_prefix')}  ',
                  style: const TextStyle(
                    color: Color(0xFF2999D0),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                TextSpan(
                  text: order.sorderCode,
                  style: const TextStyle(
                    color: Color(0xFF2999D0),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          if (dateText != null) ...[
            const SizedBox(height: 16),
            Text(
              dateText,
              style: const TextStyle(
                color: Color(0xFF181725),
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                height: 1.43,
              ),
            ),
          ],
          const SizedBox(height: 32),
          Row(
            children: [
              _progressSegment(filled: filledSteps >= 1),
              const SizedBox(width: 4),
              _progressSegment(filled: filledSteps >= 2),
              const SizedBox(width: 4),
              _progressSegment(filled: filledSteps >= 3),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            strings.get('order_tracking_thanks'),
            style: const TextStyle(
              color: Color(0xFF626262),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              height: 1.43,
            ),
          ),
        ],
      ),
    );
  }

  static int _filledSteps(String status) {
    switch (status) {
      case 'processing':
        return 2;
      case 'ready':
      case 'delivered':
        return 3;
      case 'cancelled':
        return 0;
      default:
        return 1;
    }
  }

  static String _statusTitle(AppStrings strings, String status) {
    // Labels alignés sur le flow Assabil/ETL (pending → Traitement, etc.).
    return strings.orderStatusLabel(status);
  }

  static String? _formatOrderDate(BuildContext context, DateTime? date) {
    if (date == null) return null;
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'ar') {
      return DateFormat('d MMMM yyyy، HH:mm', 'ar').format(date.toLocal());
    }
    return DateFormat("d MMMM yyyy 'à' HH'H'mm", 'fr_FR').format(date.toLocal());
  }

  Widget _progressSegment({required bool filled}) {
    return Expanded(
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: filled
              ? AppColors.primary
              : Colors.black.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(50),
        ),
      ),
    );
  }
}

class _OrderLinesSection extends StatelessWidget {
  const _OrderLinesSection({
    required this.lines,
    required this.strings,
  });

  final List<OrderLineEntity> lines;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final count = lines.length;
    final countLabel = count == 1
        ? strings.get('cart_products_one', params: {'count': '$count'})
        : strings.get('cart_products_many', params: {'count': '$count'});

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.get('order_tracking_your_order'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  countLabel,
                  style: const TextStyle(
                    color: Color(0xFF2999D0),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                strings.get('order_tracking_no_lines'),
                style: const TextStyle(
                  color: Color(0xFF7C7C7C),
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            ...List.generate(
              lines.length,
              (i) => _OrderLineRow(
                line: lines[i],
                index: i,
                strings: strings,
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderLineRow extends StatelessWidget {
  const _OrderLineRow({
    required this.line,
    required this.index,
    required this.strings,
  });

  final OrderLineEntity line;
  final int index;
  final AppStrings strings;

  static String _fmtQty(double qty) =>
      qty.toStringAsFixed(qty == qty.roundToDouble() ? 0 : 1);

  @override
  Widget build(BuildContext context) {
    final orderedLabel = line.quantity > 0
        ? strings.get(
            'order_tracking_qty_ordered',
            params: {'qty': _fmtQty(line.quantity)},
          )
        : null;
    final validatedLabel = line.blQuantity != null
        ? strings.get(
            'order_tracking_qty_validated',
            params: {'qty': _fmtQty(line.blQuantity!)},
          )
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == 0
                ? const Color(0xFFDADADA)
                : const Color(0xFFEFF1F5),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductThumbnail(
            imagePath: line.imagePath,
            width: 64,
            height: 64,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.productName,
                  style: const TextStyle(
                    color: Color(0xFF181725),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.10,
                    height: 1.13,
                  ),
                ),
                if (line.productCode.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    line.productCode,
                    style: const TextStyle(
                      color: Color(0xFF7C7C7C),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      height: 1.29,
                    ),
                  ),
                ],
                if (orderedLabel != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    orderedLabel,
                    style: const TextStyle(
                      color: Color(0xFF7C7C7C),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      height: 1.29,
                    ),
                  ),
                ],
                if (validatedLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    validatedLabel,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.29,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PriceFormat.dhText(
            line.lineAmount,
            style: const TextStyle(
              color: Color(0xFF181725),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.13,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentDetailsCard extends StatelessWidget {
  const _PaymentDetailsCard({
    required this.order,
    required this.strings,
  });

  final OrderEntity order;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(34),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: Text(
              strings.get('order_tracking_payment_details'),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.get('order_tracking_total'),
                  style: const TextStyle(
                    color: Color(0xFF7C7C7C),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                PriceFormat.dhText(
                  order.amount,
                  style: const TextStyle(
                    color: Color(0xFF181725),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (order.blAmount != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.get('order_tracking_bl_amount'),
                    style: const TextStyle(
                      color: Color(0xFF7C7C7C),
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  PriceFormat.dhText(
                    order.blAmount!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.credit_card_outlined,
                  color: Color(0xFF7C7C7C),
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _paymentLabel(strings, order.paymentMode),
                    style: const TextStyle(
                      color: Color(0xFF7C7C7C),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEBEBEB), width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.get('order_tracking_total_amount'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                PriceFormat.dhText(
                  order.total,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  static String _paymentLabel(AppStrings strings, String paymentMode) {
    switch (paymentMode) {
      case 'carte':
        return strings.get(
          'order_tracking_card_ending',
          params: {'digits': '1234'},
        );
      case 'deduction_salaire':
      case 'salaire':
        return strings.get('payment_salary');
      case 'especes':
      default:
        return strings.get('order_tracking_cash_payment');
    }
  }
}
