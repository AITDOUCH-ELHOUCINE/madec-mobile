import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneConfirmationAppBar extends StatelessWidget {
  const PhoneConfirmationAppBar({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _CircleBackButton(onPressed: onBack),
          const Expanded(
            child: Text(
              'Confirmation',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF00578F),
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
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
        color: const Color(0xFFE4EFF6),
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

class LabeledPhoneField extends StatelessWidget {
  const LabeledPhoneField({
    required this.controller,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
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
      decoration: const InputDecoration(
        labelText: 'Numéro de téléphone ',
        labelStyle: TextStyle(
          color: Color(0xFF64748B),
          fontSize: 12,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
          height: 1.33,
          letterSpacing: 0.04,
        ),
        floatingLabelStyle: TextStyle(
          color: Color(0xFF64748B),
          fontSize: 12,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Color(0xFF00578F), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Color(0xFF00578F), width: 2),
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
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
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
      ),
    );
  }
}

class OtpCodeInputRow extends StatefulWidget {
  const OtpCodeInputRow({
    required this.onCompleted,
    super.key,
  });

  final ValueChanged<String> onCompleted;

  @override
  State<OtpCodeInputRow> createState() => _OtpCodeInputRowState();
}

class _OtpCodeInputRowState extends State<OtpCodeInputRow> {
  static const _length = 5;

  final _controllers = List.generate(_length, (_) => TextEditingController());
  final _focusNodes = List.generate(_length, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String value) {
    final digit = value.replaceAll(RegExp(r'\D'), '');
    if (digit.length > 1) {
      _fillFromPaste(index, digit);
      return;
    }

    _controllers[index].text = digit;
    _controllers[index].selection = TextSelection.collapsed(offset: digit.length);

    if (digit.isNotEmpty && index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (digit.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    _maybeComplete();
  }

  void _fillFromPaste(int startIndex, String digits) {
    var cursor = startIndex;
    for (var i = 0; i < digits.length && cursor < _length; i++) {
      _controllers[cursor].text = digits[i];
      cursor++;
    }
    if (cursor < _length) {
      _focusNodes[cursor].requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
    _maybeComplete();
  }

  void _maybeComplete() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length == _length) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < _length; index++) ...[
          if (index > 0) const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 21),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFDDDDDD), width: 1.6),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: const TextStyle(
                  color: Color(0xFF252525),
                  fontSize: 20,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) => _onChanged(index, value),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
