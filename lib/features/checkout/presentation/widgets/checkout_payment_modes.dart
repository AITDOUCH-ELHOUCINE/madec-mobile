import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/theme/app_colors.dart';

class CheckoutPaymentModes extends StatelessWidget {
  const CheckoutPaymentModes({
    required this.strings,
    required this.availableModes,
    required this.selectedMode,
    required this.onModeChanged,
    super.key,
  });

  final AppStrings strings;
  final List<String> availableModes;
  final String? selectedMode;
  final ValueChanged<String> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (availableModes.contains('carte')) ...[
          _PaymentModeCard(
            title: strings.get('payment_card'),
            description: strings.get('checkout_card_desc'),
            selected: selectedMode == 'carte',
            onTap: () => onModeChanged('carte'),
          ),
          const SizedBox(height: 16),
        ],
        if (availableModes.contains('especes'))
          _PaymentModeCard(
            title: strings.get('payment_cash'),
            description: strings.get('checkout_cash_desc'),
            selected: selectedMode == 'especes',
            onTap: () => onModeChanged('especes'),
          ),
      ],
    );
  }
}

class _PaymentModeCard extends StatelessWidget {
  const _PaymentModeCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE8F3FB) : AppColors.surface,
            borderRadius: BorderRadius.circular(9),
            border: selected
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PaymentRadio(selected: selected),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1E1E1E),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF979797),
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.20,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentRadio extends StatelessWidget {
  const _PaymentRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD9D9D9), width: 2),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.primary : Colors.transparent,
        ),
      ),
    );
  }
}
