import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

/// Figma — nouveau numéro de téléphone + Enregistrer (statique).
class NewPhonePage extends StatefulWidget {
  const NewPhonePage({super.key});

  @override
  State<NewPhonePage> createState() => _NewPhonePageState();
}

class _NewPhonePageState extends State<NewPhonePage> {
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
      context.go('/profile/verify-phone');
    }
  }

  void _save() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    context.go('/profile/info');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PhoneConfirmationAppBar(onBack: _goBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 32, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saisissez votre nouveau\nnuméro de téléphone',
                      style: TextStyle(
                        color: Color(0xFF181725),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    PhoneHintField(
                      controller: _phoneController,
                      onSubmitted: _save,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PhoneConfirmationButton(
                label: 'Enregistrer',
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
