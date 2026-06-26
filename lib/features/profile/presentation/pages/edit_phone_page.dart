import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

class EditPhonePage extends StatefulWidget {
  const EditPhonePage({super.key});

  @override
  State<EditPhonePage> createState() => _EditPhonePageState();
}

class _EditPhonePageState extends State<EditPhonePage> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final phone = context.read<AuthBloc>().state.user?.phone ?? '';
    _phoneController = TextEditingController(text: phone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _confirm() {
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
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/profile/info');
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 32, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confirmez votre téléphone ',
                      style: TextStyle(
                        color: Color(0xFF181725),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Entrez votre numéro de téléphone pour recevoir un code par SMS et accéder à votre compte.',
                      style: TextStyle(
                        color: Color(0xFF252525),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.38,
                      ),
                    ),
                    const SizedBox(height: 32),
                    LabeledPhoneField(
                      controller: _phoneController,
                      onSubmitted: _confirm,
                    ),
                  ],
                ),
              ),
            ),
            PhoneConfirmationButton(
              label: 'Confirmer',
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
