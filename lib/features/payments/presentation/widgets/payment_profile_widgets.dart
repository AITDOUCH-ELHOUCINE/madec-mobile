import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_madec/features/payments/domain/entities/saved_card_entity.dart';

class PaymentProfileAppBar extends StatelessWidget {
  const PaymentProfileAppBar({
    required this.title,
    required this.onBack,
    super.key,
  });

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _CircleBackButton(onPressed: onBack),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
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

class PaymentBottomButton extends StatelessWidget {
  const PaymentBottomButton({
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
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          width: double.infinity,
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
      ),
    );
  }
}

class PaymentFormField extends StatelessWidget {
  const PaymentFormField({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      style: const TextStyle(
        color: Color(0xFF020617),
        fontSize: 16,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      decoration: InputDecoration(
        counterText: '',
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
    );
  }
}

class SavedCardTile extends StatelessWidget {
  const SavedCardTile({
    required this.card,
    required this.onTap,
    required this.onDelete,
    this.showDeleteButton = true,
    this.showSelectionIndicator = false,
    super.key,
  });

  final SavedCardEntity card;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool showDeleteButton;
  final bool showSelectionIndicator;

  @override
  Widget build(BuildContext context) {
    final selected = card.isSelected;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 83,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFDFF1FC) : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? const Color(0xFF00578F) : const Color(0xFFE2E2E2),
          ),
        ),
        child: Row(
          children: [
            CardBrandLogo(brand: card.brand, compact: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    card.label,
                    style: TextStyle(
                      color: selected
                          ? const Color(0xFF00578F)
                          : const Color(0xFF1C1B1F),
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.maskedNumber,
                    style: TextStyle(
                      color: selected
                          ? const Color(0xFF1E1E1E)
                          : const Color(0xFF979797),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      height: 1.14,
                      letterSpacing: 0.14,
                    ),
                  ),
                ],
              ),
            ),
            if (showSelectionIndicator && selected)
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF00578F),
                  shape: BoxShape.circle,
                ),
              )
            else if (showDeleteButton)
              IconButton(
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFFFF0000),
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CardBrandLogo extends StatelessWidget {
  const CardBrandLogo({
    required this.brand,
    this.compact = false,
    super.key,
  });

  final CardBrand brand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 40.0 : 52.0;
    final height = compact ? 23.0 : 36.0;

    return SizedBox(
      width: width,
      height: height,
      child: switch (brand) {
        CardBrand.visa => _VisaLogo(compact: compact),
        CardBrand.mastercard => _MastercardLogo(compact: compact),
        CardBrand.amex => _AmexLogo(compact: compact),
        CardBrand.other => _GenericCardLogo(compact: compact),
      },
    );
  }
}

class CardBrandLogosRow extends StatelessWidget {
  const CardBrandLogosRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const _BrandBadge(width: 52, child: _VisaLogo(compact: false)),
        const SizedBox(width: 16),
        const _BrandBadge(width: 52.8, child: _MastercardLogo(compact: false)),
        const SizedBox(width: 16),
        const _BrandBadge(
          width: 55.75,
          child: Center(
            child: Text(
              'AMEX',
              style: TextStyle(
                color: Color(0xFF15195A),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 93.23,
          height: 36,
          child: _DiscoverLogo(),
        ),
      ],
    );
  }
}

/// Figma — zone sous le champ Étiquette, logos centrés en bas.
class CardBrandLogosSection extends StatelessWidget {
  const CardBrandLogosSection({super.key});

  static const _sectionHeight = 143.84;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _sectionHeight,
      width: double.infinity,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: CardBrandLogosRow(),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge({required this.child, this.width = 52});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFF3F3F3)),
      ),
      child: child,
    );
  }
}

class _VisaLogo extends StatelessWidget {
  const _VisaLogo({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'VISA',
        style: TextStyle(
          color: const Color(0xFF15195A),
          fontSize: compact ? 11 : 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _MastercardLogo extends StatelessWidget {
  const _MastercardLogo({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 10.0 : 14.0;
    return Center(
      child: SizedBox(
        width: size * 2.2,
        height: size * 1.4,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB001B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 0,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  color: Color(0xFFF79E1B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmexLogo extends StatelessWidget {
  const _AmexLogo({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'AMEX',
        style: TextStyle(
          color: const Color(0xFF15195A),
          fontSize: compact ? 8 : 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DiscoverLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFFFEB511),
              shape: BoxShape.circle,
            ),
          ),
        ),
        const Center(
          child: Text(
            'DISC',
            style: TextStyle(
              color: Colors.black,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _GenericCardLogo extends StatelessWidget {
  const _GenericCardLogo({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.credit_card,
      color: const Color(0xFF00578F),
      size: compact ? 20 : 24,
    );
  }
}

CardBrand detectCardBrand(String number) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('4')) return CardBrand.visa;
  if (RegExp(r'^5[1-5]').hasMatch(digits)) return CardBrand.mastercard;
  if (RegExp(r'^3[47]').hasMatch(digits)) return CardBrand.amex;
  return CardBrand.other;
}
