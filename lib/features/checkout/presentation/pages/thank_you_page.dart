import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_state.dart';

class ThankYouPage extends StatefulWidget {
  const ThankYouPage({super.key});

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NotificationsBloc>().add(NotificationsBadgeRefreshRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      builder: (context, state) {
        final orders = state.completedOrders;
        final first = orders.isNotEmpty ? orders.first : null;
        final strings = AppStringsScope.of(context);
        final isCashPending =
            first != null && first.status == 'pending' && first.paymentMode == 'especes';

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),
          body: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: isCashPending
                              ? const Color(0xFFFFF8E1)
                              : const Color(0xFFC5EBCA),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCashPending
                                ? const Color(0xFFFFB300)
                                : const Color(0xFF059F17),
                            width: 3,
                          ),
                        ),
                        child: Icon(
                          isCashPending ? Icons.hourglass_top : Icons.check_rounded,
                          size: 80,
                          color: isCashPending
                              ? const Color(0xFFFFB300)
                              : const Color(0xFF059F17),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        isCashPending
                            ? strings.get('checkout_cash_pending')
                            : 'Commande validee !',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      if (isCashPending)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            strings.get('checkout_cash_pending_hint'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF7C7C7C)),
                          ),
                        ),
                      if (first != null)
                        Text(
                          '${first.sorderCode} - ${PriceFormat.dh(first.total)}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(color: Color(0xFF7C7C7C)),
                        ),
                      if (orders.length > 1)
                        Text(strings.get('thank_you_orders_created', params: {'count': '${orders.length}'})),
                    ],
                  ),
                ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (first != null) {
                            context.push('/profile/orders/${first.id}');
                          } else {
                            context.push('/profile/orders');
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        child: Text(strings.get('thank_you_view_orders'), style: const TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () => context.go('/home'),
                        child: Text(strings.get('thank_you_back_home')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
