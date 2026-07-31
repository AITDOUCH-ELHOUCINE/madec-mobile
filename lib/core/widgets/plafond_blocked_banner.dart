import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/services/cart_service.dart';

/// Full-width banner when the account is blocked (plafond at 0).
class PlafondBlockedBanner extends StatelessWidget {
  const PlafondBlockedBanner({super.key});

  static const _bg = Color(0xFFFFC9CF);
  static const _fg = Color(0xFFEB001B);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartService.instance.plafondRemainingNotifier,
      builder: (context, _) {
        if (!CartService.instance.isPlafondBlocked) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: _bg,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                'assets/icons/navigation-bar/Vector.svg',
                width: 26,
                height: 26,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.s.get('account_blocked_message'),
                  style: const TextStyle(
                    color: _fg,
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.29,
                    letterSpacing: 0.10,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
