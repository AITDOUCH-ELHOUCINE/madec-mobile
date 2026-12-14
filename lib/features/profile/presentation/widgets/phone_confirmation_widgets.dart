import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';

class PhoneConfirmationAppBar extends StatelessWidget {
  const PhoneConfirmationAppBar({
    required this.onBack,
    this.title,
    super.key,
  });

  final VoidCallback onBack;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _CircleBackButton(onPressed: onBack),
          if (title != null)
            Expanded(
              child: Text(
                title!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF00578F),
                  fontSize: 20,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: const Color(0xFFF8F8F8),
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: const Center(
            child: Icon(
              Icons.chevron_left,
              color: Color(0xFF00578F),
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

/// Returns the Moroccan mobile/fixed number without separators, or null (after
/// telling the user why) when the input is empty or malformed.
String? validatedPhone(BuildContext context, String input) {
  final phone = input.replaceAll(RegExp(r'[\s.\-()]'), '');
  if (RegExp(r'^(?:0|\+212|00212)[5-7]\d{8}$').hasMatch(phone)) return phone;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(
        context.s.get(phone.isEmpty ? 'phone_required' : 'phone_invalid'),
      ),
    ));
  return null;
}

/// Figma — champ avec hint « Téléphone », bordure #E2E8F0.
class PhoneHintField extends StatelessWidget {
  const PhoneHintField({
    required this.controller,
    this.hint = 'Téléphone',
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      style: const TextStyle(
        color: Color(0xFF020617),
        fontSize: 16,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 16,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.all(16),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF00578F), width: 1.5),
        ),
      ),
      onFieldSubmitted: (_) => onSubmitted?.call(),
    );
  }
}

class PhoneConfirmationButton extends StatelessWidget {
  const PhoneConfirmationButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: outlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF00578F)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF00578F),
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00578F),
                disabledBackgroundColor: const Color(0xFF00578F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
            ),
    );
  }
}
