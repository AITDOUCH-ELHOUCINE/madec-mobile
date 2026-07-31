import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/services/cart_service.dart';

/// Floating pill above bottom nav when account is blocked.
class PlafondBlockedChip extends StatelessWidget {
  const PlafondBlockedChip({super.key});

  static const _bg = Color(0xFFEB001B);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartService.instance.plafondRemainingNotifier,
      builder: (context, _) {
        if (!CartService.instance.isPlafondBlocked) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(66),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x23EB001B),
                    blurRadius: 6,
                    offset: Offset(0, 4.8),
                  ),
                  BoxShadow(
                    color: Color(0x23EB001B),
                    blurRadius: 20,
                    offset: Offset(-6, 11.6),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _bg,
                  borderRadius: BorderRadius.circular(66),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/navigation-bar/Group 427319067.svg',
                      width: 26,
                      height: 26,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        context.s.get('account_blocked_short'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
