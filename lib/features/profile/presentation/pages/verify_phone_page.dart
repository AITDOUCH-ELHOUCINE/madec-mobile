import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

class VerifyPhonePage extends StatefulWidget {
  const VerifyPhonePage({this.phone, super.key});

  final String? phone;

  @override
  State<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends State<VerifyPhonePage> {
  bool _submitted = false;

  String get _phoneNumber {
    final fromRoute = widget.phone;
    if (fromRoute != null && fromRoute.isNotEmpty) return fromRoute;
    return context.read<AuthBloc>().state.user?.phone ?? '';
  }

  void _verify(String code) {
    if (code.length != 5 || _submitted) return;
    setState(() => _submitted = true);
    final phone = _phoneNumber.trim();
    if (phone.isNotEmpty) {
      context.read<AuthBloc>().add(AuthUpdateProfileRequested(phone: phone));
    } else {
      context.go('/profile/info');
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = _phoneNumber;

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
                    context.go('/profile/edit-phone');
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
                        'Saisissez le code',
                        style: TextStyle(
                          color: Color(0xFF181725),
                          fontSize: 24,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            color: Color(0xFF252525),
                            fontSize: 16,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            height: 1.38,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'Insérez le code à 5 chiffres que vous avez reçu par SMS au ',
                            ),
                            TextSpan(
                              text: phone,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      OtpCodeInputRow(onCompleted: _verify),
                      const SizedBox(height: 32),
                      TextButton(
                        onPressed: () {
                          // TODO: resend SMS code
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Renvoyer le code',
                          style: TextStyle(
                            color: Color(0xFF252525),
                            fontSize: 14,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            height: 1.71,
                          ),
                        ),
                      ),
                      if (_submitted)
                        const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF00578F),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
