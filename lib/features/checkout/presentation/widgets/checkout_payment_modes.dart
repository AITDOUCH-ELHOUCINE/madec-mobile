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
    final modes = widget.availableModes;
    // Un seul mode → affichage informatif (déjà auto-sélectionné).
    final showChoice = modes.length > 1;

    return Column(
      children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          _buildModeCard(modes[i], selectable: showChoice),
        ],
      ],
    );
  }

  Widget _buildModeCard(String mode, {required bool selectable}) {
    final selected = widget.selectedMode == mode;
    final onTap = selectable ? () => widget.onModeChanged(mode) : () {};

    switch (mode) {
      case 'carte':
        return _PaymentModeCard(
          title: widget.strings.get('payment_card'),
          selected: selected,
          onTap: onTap,
          expandedChild: _SavedCardsSection(
            strings: widget.strings,
            cardModeSelected: selected,
            onCardSelected: () => widget.onModeChanged('carte'),
          ),
        );
      case 'deduction_salaire':
        return _PaymentModeCard(
          title: widget.strings.get('payment_salary'),
          description: widget.strings.get('checkout_salary_desc'),
          selected: selected,
          onTap: onTap,
        );
      case 'especes':
      default:
        return _PaymentModeCard(
          title: widget.strings.get('payment_cash'),
          description: widget.strings.get('checkout_cash_desc'),
          selected: selected,
          onTap: onTap,
        );
    }
  }
}

class _SavedCardsSection extends StatelessWidget {
  const _SavedCardsSection({
    required this.strings,
    required this.cardModeSelected,
    required this.onCardSelected,
  });

  final AppStrings strings;
  final bool cardModeSelected;
  final VoidCallback onCardSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: ValueListenableBuilder(
        valueListenable: SavedCardsService.instance.cards,
        builder: (context, cards, _) {
          return Column(
            children: [
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SavedCardTile(
                    card: card,
                    onTap: () {
                      onCardSelected();
                      SavedCardsService.instance.select(card.id);
                    },
                    onDelete: () => SavedCardsService.instance.remove(card.id),
                    showDeleteButton: false,
                    showSelectionIndicator: true,
                  ),
                ),
              InkWell(
                onTap: cardModeSelected
                    ? () {
                        onCardSelected();
                        context.push('/profile/cards/add');
                      }
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: cardModeSelected
                          ? AppColors.primary
                          : const Color(0xFFE2E2E2),
                    ),
                  ),
                  child: Text(
                    strings.get('checkout_add_card'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: cardModeSelected
                          ? AppColors.primary
                          : const Color(0xFFB7B7B7),
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.5,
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
    required this.selected,
    required this.onTap,
    this.description,
    this.expandedChild,
  });

  final String title;
  final String? description;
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: selected
                ? Border.all(color: AppColors.primary, width: 2)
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
                      style: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : const Color(0xFF1E1E1E),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.20,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        description!,
                        style: const TextStyle(
                          color: Color(0xFF979797),
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.20,
                        ),
                      ),
                    ],
                    if (expandedChild != null) expandedChild!,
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
