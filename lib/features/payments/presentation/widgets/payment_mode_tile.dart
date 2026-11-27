import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

class PaymentModeOption {
  const PaymentModeOption({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String mode;
  final String title;
  final String subtitle;
  final IconData icon;

  static PaymentModeOption? forMode(String mode) {
    final s = AppStrings.I;
    switch (mode) {
      case 'carte':
        return PaymentModeOption(
          mode: 'carte',
          title: s.get('payment_card'),
          subtitle: s.get('payment_card_desc'),
          icon: Icons.credit_card_rounded,
        );
      case 'especes':
        return PaymentModeOption(
          mode: 'especes',
          title: s.get('payment_cash'),
          subtitle: s.get('payment_cash_desc'),
          icon: Icons.payments_rounded,
        );
      case 'deduction_salaire':
      case 'salaire':
        return PaymentModeOption(
          mode: 'deduction_salaire',
          title: s.get('payment_salary'),
          subtitle: s.get('checkout_salary_desc'),
          icon: Icons.account_balance_wallet_rounded,
        );
      default:
        return null;
    }
  }
}

class PaymentModeTile extends StatelessWidget {
  const PaymentModeTile({
    required this.option,
    this.selected = false,
    this.onTap,
    this.showRadio = false,
    super.key,
  });

  final PaymentModeOption option;
  final bool selected;
  final VoidCallback? onTap;
  final bool showRadio;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : colors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(option.icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (showRadio)
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : colors.textMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String paymentModeAccountLabel(String mode) {
  final s = AppStrings.I;
  switch (mode) {
    case 'carte':
      return s.get('payment_card_only');
    case 'les_deux':
      return s.get('payment_card_and_cash');
    case 'especes':
    default:
      return s.get('payment_cash_only');
  }
}
