import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:my_madec/features/payments/domain/entities/saved_card_entity.dart';
import 'package:my_madec/features/payments/presentation/widgets/payment_profile_widgets.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _labelController = TextEditingController();

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final number = _numberController.text.replaceAll(RegExp(r'\D'), '');
    if (number.length < 4) return;

    final label = _labelController.text.trim().isNotEmpty
        ? _labelController.text.trim()
        : 'Nom de la carte';

    await SavedCardsService.instance.add(
      SavedCardEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: label,
        last4: number.substring(number.length - 4),
        brand: detectCardBrand(number),
        isSelected: true,
      ),
    );

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PaymentProfileAppBar(
              title: 'Ajouter une nouvelle carte',
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/profile/cards');
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PaymentFormField(
                      controller: _holderController,
                      hint: 'Nom du titulaire de la carte',
                    ),
                    const SizedBox(height: 16),
                    PaymentFormField(
                      controller: _numberController,
                      hint: 'Numéro de la carte ',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(19),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 204,
                          child: PaymentFormField(
                            controller: _expiryController,
                            hint: 'Date d’expiration',
                            keyboardType: TextInputType.datetime,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9/]'),
                              ),
                              LengthLimitingTextInputFormatter(5),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 154,
                          child: PaymentFormField(
                            controller: _cvcController,
                            hint: 'CVC',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PaymentFormField(
                      controller: _labelController,
                      hint: 'Étiquette',
                    ),
                    const SizedBox(height: 48),
                    const CardBrandLogosRow(),
                  ],
                ),
              ),
            ),
            PaymentBottomButton(
              label: 'Enregistrer',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
