import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_strings.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    required this.status,
    this.compact = false,
    super.key,
  });

  final String status;
  /// Home carousel: full-width color bar, no inner padding, larger text.
  final bool compact;

  static ({Color background, Color foreground}) colorsFor(String status) {
    switch (status) {
      case 'validated':
      case 'delivered':
        return (
          background: const Color(0xFFD4EDDA),
          foreground: const Color(0xFF1B7A3D),
        );
      case 'cancelled':
        return (
          background: const Color(0xFFFFD0D0),
          foreground: const Color(0xFFD32F2F),
        );
      case 'pending':
        return (
          background: const Color(0xFFFFF3E0),
          foreground: const Color(0xFFE65100),
        );
      case 'processing':
        return (
          background: const Color(0xFFE3F2FD),
          foreground: const Color(0xFF1565C0),
        );
      case 'ready':
        return (
          background: const Color(0xFFE0F7FA),
          foreground: const Color(0xFF00838F),
        );
      default:
        return (
          background: const Color(0xFFF1F5F9),
          foreground: const Color(0xFF64748B),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    final colors = colorsFor(status);
    final label = strings.orderStatusLabel(status);

    if (compact) {
      return Container(
        width: double.infinity,
        color: colors.background,
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            color: colors.foreground,
            fontSize: 15,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.foreground,
          fontSize: 13,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
