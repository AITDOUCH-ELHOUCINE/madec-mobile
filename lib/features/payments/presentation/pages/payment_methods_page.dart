import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:my_madec/features/payments/presentation/widgets/payment_profile_widgets.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  @override
  void initState() {
    super.initState();
    SavedCardsService.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.s;

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PaymentProfileAppBar(
              title: strings.get('payment_methods_title'),
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/profile');
                }
              },
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: SavedCardsService.instance.isLoading,
                builder: (context, loading, _) {
                  if (loading && SavedCardsService.instance.cards.value.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return ValueListenableBuilder(
                    valueListenable: SavedCardsService.instance.cards,
                    builder: (context, cards, _) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 32, 32, 16),
                        children: [
                          Text(
                            strings.get('payment_saved_cards_heading'),
                            style: TextStyle(
                              color: Color(0xFF181725),
                              fontSize: 24,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 32),
                          if (cards.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Text(
                                strings.get('payment_no_cards'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF979797),
                                  fontSize: 16,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            )
                          else
                            ...cards.map(
                              (card) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: SavedCardTile(
                                  card: card,
                                  onTap: () =>
                                      SavedCardsService.instance.select(card.id),
                                  onDelete: () =>
                                      SavedCardsService.instance.remove(card.id),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            PaymentBottomButton(
              label: strings.get('checkout_add_card'),
              onPressed: () => context.push('/profile/cards/add'),
            ),
          ],
        ),
      ),
    );
  }
}
