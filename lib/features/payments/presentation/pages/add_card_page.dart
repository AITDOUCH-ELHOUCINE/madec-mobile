import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:my_madec/features/payments/domain/entities/saved_card_entity.dart';
import 'package:my_madec/features/payments/presentation/widgets/add_card_error_view.dart';
import 'package:my_madec/features/payments/presentation/widgets/payment_profile_widgets.dart';

/// Figma AjouterUneNouvelleCarte — formulaire d'ajout de carte bancaire.
class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  static const _fieldGap = 24.0;

  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _labelController = TextEditingController();

  bool _isSaving = false;
  bool _hasError = false;

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile/cards');
    }
  }

  Future<void> _save() async {
    final number = _numberController.text.replaceAll(RegExp(r'\D'), '');
    final strings = context.s;
    if (number.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.get('payment_card_number_invalid'))),
      );
      return;
    }

    final label = _labelController.text.trim().isNotEmpty
        ? _labelController.text.trim()
        : strings.get('checkout_card_generic');

    setState(() {
      _isSaving = true;
      _hasError = false;
    });

    final ok = await SavedCardsService.instance.add(
      SavedCardEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: label,
        last4: number.substring(number.length - 4),
        brand: detectCardBrand(number),
        isSelected: true,
      ),
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (ok) {
      context.pop();
      return;
    }

    setState(() => _hasError = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return AddCardErrorView(onDismiss: _goBack);
    }

    final strings = context.s;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PaymentProfileAppBar(
              title: strings.get('checkout_add_card'),
              onBack: _goBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PaymentFormField(
                      controller: _holderController,
                      hint: strings.get('payment_card_holder'),
                    ),
                    const SizedBox(height: _fieldGap),
                    PaymentFormField(
                      controller: _numberController,
                      hint: strings.get('payment_card_number'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(19),
                      ],
                    ),
                    const SizedBox(height: _fieldGap),
                    Row(
                      children: [
                        Expanded(
                          flex: 204,
                          child: PaymentFormField(
                            controller: _expiryController,
                            hint: strings.get('payment_card_expiry'),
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
                            hint: strings.get('payment_card_cvc'),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: _fieldGap),
                    PaymentFormField(
                      controller: _labelController,
                      hint: strings.get('payment_card_label'),
                    ),
                    const CardBrandLogosSection(),
                  ],
                ),
              ),
            ),
            PaymentBottomButton(
              label: strings.get('payment_save'),
              onPressed: _isSaving ? null : _save,
              isLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }
}
