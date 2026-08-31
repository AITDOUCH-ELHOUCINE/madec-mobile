import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:my_madec/features/payments/presentation/widgets/payment_profile_widgets.dart';

class CheckoutPaymentModes extends StatefulWidget {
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
  State<CheckoutPaymentModes> createState() => _CheckoutPaymentModesState();
}

class _CheckoutPaymentModesState extends State<CheckoutPaymentModes> {
  @override
  void initState() {
    super.initState();
    if (widget.availableModes.contains('carte')) {
      SavedCardsService.instance.ensureLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.availableModes.contains('carte')) ...[
          _PaymentModeCard(
            title: widget.strings.get('payment_card'),
            description: widget.strings.get('checkout_card_desc'),
            selected: widget.selectedMode == 'carte',
            onTap: () => widget.onModeChanged('carte'),
            expandedChild: widget.selectedMode == 'carte'
                ? _SavedCardsSection(strings: widget.strings)
                : null,
          ),
          const SizedBox(height: 16),
        ],
        if (widget.availableModes.contains('especes')) ...[
          _PaymentModeCard(
            title: widget.strings.get('payment_cash'),
            description: widget.strings.get('checkout_cash_desc'),
            selected: widget.selectedMode == 'especes',
            onTap: () => widget.onModeChanged('especes'),
          ),
          const SizedBox(height: 16),
        ],
        // Figma "Mode de paiement" (Salarié 1/2) — UI only, no backend yet.
        _PaymentModeCard(
          title: widget.strings.get('payment_salary'),
          description: widget.strings.get('checkout_salary_desc'),
          selected: widget.selectedMode == 'salaire',
          onTap: () => widget.onModeChanged('salaire'),
        ),
      ],
    );
  }
}

class _SavedCardsSection extends StatelessWidget {
  const _SavedCardsSection({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ValueListenableBuilder(
        valueListenable: SavedCardsService.instance.cards,
        builder: (context, cards, _) {
          return Column(
            children: [
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SavedCardTile(
                    card: card,
                    onTap: () => SavedCardsService.instance.select(card.id),
                    onDelete: () => SavedCardsService.instance.remove(card.id),
                  ),
                ),
              InkWell(
                onTap: () => context.push('/profile/cards/add'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E2E2)),
                  ),
                  child: Text(
                    strings.get('checkout_add_card'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFADBCC3),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentModeCard extends StatelessWidget {
  const _PaymentModeCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.expandedChild,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final Widget? expandedChild;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
              if (expandedChild != null) expandedChild!,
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
