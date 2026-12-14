import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

/// Saisie et enregistrement du numéro (aucun envoi SMS / WhatsApp).
class EditPhonePage extends StatefulWidget {
  const EditPhonePage({super.key});

  @override
  State<EditPhonePage> createState() => _EditPhonePageState();
}

class _EditPhonePageState extends State<EditPhonePage> {
  final _phoneController = TextEditingController();
  bool _saving = false;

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

  Future<void> _save() async {
    if (_saving) return;
    final phone = validatedPhone(context, _phoneController.text);
    if (phone == null) return;
    final authBloc = context.read<AuthBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final savedMessage = context.s.get('phone_saved');
    setState(() => _saving = true);
    final done = authBloc.stream.firstWhere((s) => !s.isLoading);
    authBloc.add(AuthUpdateProfileRequested(phone: phone));
    final result = await done;
    if (!mounted) return;
    setState(() => _saving = false);
    final error = result.errorMessage;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(error ?? savedMessage)));
    if (error == null) _goBack();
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
              title: context.s.get('profile_edit_phone_title'),
              onBack: _goBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 32, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.s.get('phone_new_heading'),
                      style: const TextStyle(
                        color: Color(0xFF181725),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.s.get('phone_new_subtitle'),
                      style: const TextStyle(
                        color: Color(0xFF252525),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.38,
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
                label: context.s.get('phone_save'),
                isLoading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
