import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

/// Figma Telephone — saisie du numéro + choix WhatsApp / SMS (statique).
class EditPhonePage extends StatefulWidget {
  const EditPhonePage({super.key});

  @override
  State<EditPhonePage> createState() => _EditPhonePageState();
}

class _EditPhonePageState extends State<EditPhonePage> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile/info');
    }
  }

  void _continueFlow() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    context.push('/profile/verify-phone', extra: phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PhoneConfirmationAppBar(
              title: 'Numéro de téléphone',
              onBack: _goBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 32, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saisissez votre numéro\nde téléphone',
                      style: TextStyle(
                        color: Color(0xFF181725),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Nous enverrons un code de vérification\nà 5 chiffres sur ce numéro par WhatsApp ou SMS en fonction de votre choix.',
                      style: TextStyle(
                        color: Color(0xFF252525),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.38,
                      ),
                    ),
                    const SizedBox(height: 32),
                    PhoneHintField(controller: _phoneController),
                  ],
                ),
              ),
            ),
            PhoneDualChannelActions(
              onWhatsApp: _continueFlow,
              onSms: _continueFlow,
            ),
          ],
        ),
      ),
    );
  }
}
