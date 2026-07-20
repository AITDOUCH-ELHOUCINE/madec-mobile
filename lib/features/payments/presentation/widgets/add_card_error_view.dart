import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/payments/presentation/widgets/payment_profile_widgets.dart';

/// Figma AjouterUneNouvelleCarte — état erreur avec illustration Group 427319049.
class AddCardErrorView extends StatelessWidget {
  const AddCardErrorView({required this.onDismiss, super.key});

  static const _background = Color(0xFFF8F8F8);
  static const _titleColor = Color(0xFF263238);

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final strings = context.s;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/Group 427319049.png',
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      strings.get('error_occurred_title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _titleColor,
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.get('error_try_later'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _titleColor,
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ColoredBox(
              color: _background,
              child: PaymentBottomButton(
                label: strings.get('common_got_it'),
                onPressed: onDismiss,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
