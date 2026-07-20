import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/profile/presentation/widgets/phone_confirmation_widgets.dart';

/// Figma — saisie du code OTP à 5 chiffres (statique).
class VerifyPhonePage extends StatefulWidget {
  const VerifyPhonePage({this.phone, super.key});

  final String? phone;

  static const _fallbackPhone = '0640929453';

  @override
  State<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends State<VerifyPhonePage> {
  String get _phoneNumber {
    final fromRoute = widget.phone?.trim();
    if (fromRoute != null && fromRoute.isNotEmpty) return fromRoute;
    return VerifyPhonePage._fallbackPhone;
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile/edit-phone');
    }
  }

  void _onCodeCompleted(String code) {
    if (code.length != 5) return;
    context.go('/profile/new-phone');
  }

  @override
  Widget build(BuildContext context) {
    final phone = _phoneNumber;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PhoneConfirmationAppBar(onBack: _goBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 32, 32, 16),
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
                    OtpCodeInputRow(onCompleted: _onCodeCompleted),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Renvoyer le code',
                        style: TextStyle(
                          color: Color(0xFF00578F),
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1.71,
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
    );
  }
}
