import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

class NewPhonePage extends StatefulWidget {
  const NewPhonePage({super.key});

  @override
  State<NewPhonePage> createState() => _NewPhonePageState();
}

class _NewPhonePageState extends State<NewPhonePage> {
  final TextEditingController _phoneController = TextEditingController();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    setState(() => _submitted = true);
    context.read<AuthBloc>().add(AuthUpdateProfileRequested(phone: phone));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          _submitted &&
          (prev.isLoading != curr.isLoading ||
              prev.errorMessage != curr.errorMessage ||
              prev.infoMessage != curr.infoMessage),
      listener: (context, state) {
        if (state.isLoading) return;
        if (state.errorMessage != null) {
          setState(() => _submitted = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
          return;
        }
        if (state.infoMessage != null) {
          context.go('/profile/info');
        }
      },
      child: Scaffold(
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
                    context.go('/profile/verify-phone');
                  }
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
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
                          height: 1.42,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Nous utiliserons ce numéro pour vous contacter concernant vos commandes.',
                        style: TextStyle(
                          color: Color(0xFF181725),
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      LabeledPhoneField(
                        controller: _phoneController,
                        onSubmitted: _save,
                      ),
                    ],
                  ),
                ),
              ),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return PhoneConfirmationButton(
                    label: 'Enregistrer',
                    isLoading: state.isLoading,
                    onPressed: state.isLoading ||
                            _phoneController.text.trim().isEmpty
                        ? null
                        : _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
