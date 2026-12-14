import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:my_madec/features/checkout/presentation/widgets/checkout_payment_modes.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_event.dart';

/// MOB-26 — Checkout payment mode selection (Figma validation commande).
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  @override
  void initState() {
    super.initState();
    context.read<CheckoutBloc>().add(CheckoutLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    final colors = context.appColors;

    return BlocConsumer<CheckoutBloc, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          (previous.completedOrders.isEmpty &&
              current.completedOrders.isNotEmpty),
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
        if (state.completedOrders.isNotEmpty) {
          context.read<CartBloc>().add(CartCleared());
          context.read<OrdersBloc>().add(OrdersLoadRequested());
          context.push('/cart/checkout/success');
        }
      },
      builder: (context, state) {
        if (state.isLoading || state.isSubmitting) {
          return Scaffold(
            backgroundColor: colors.background,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final selected = state.selectedPaymentMode;

        return ValueListenableBuilder<double?>(
          valueListenable: CartService.instance.plafondRemainingNotifier,
          builder: (context, plafond, _) {
            final exceeded =
                plafond != null && state.dueAmount > plafond;
            final canPay = selected != null &&
                (selected != 'especes' || !exceeded);

            return Scaffold(
              backgroundColor: colors.background,
              appBar: AppBar(
                backgroundColor: colors.background,
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  icon: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/cart');
                    }
                  },
                ),
                title: Text(
                  strings.get('checkout_payment_mode'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.paymentMethods.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        strings.get('checkout_no_payment'),
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    )
                  else if (state.paymentMethods.length == 1)
                    // Un seul mode autorisé → pas d'écran de choix.
                    CheckoutPaymentModes(
                      strings: strings,
                      availableModes: state.paymentMethods,
                      selectedMode: selected,
                      onModeChanged: (_) {},
                    )
                  else
                    CheckoutPaymentModes(
                      strings: strings,
                      availableModes: state.paymentMethods,
                      selectedMode: selected,
                      onModeChanged: (mode) {
                        context.read<CheckoutBloc>().add(
                              CheckoutPaymentModeChanged(mode),
                            );
                      },
                    ),
                  if (exceeded) ...[
                    const SizedBox(height: 16),
                    Text(
                      strings.get('checkout_plafond_exceeded'),
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
              bottomNavigationBar: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: !canPay || state.isSubmitting
                          ? null
                          : () {
                              context.read<CheckoutBloc>().add(
                                    CheckoutSubmitRequested(
                                      paymentMode: selected,
                                    ),
                                  );
                            },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: const Color(0xFFB5B5B5),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: const Color(0xFF2B2B2B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            strings.get(selected == 'carte'
                                ? 'checkout_pay'
                                : 'checkout_confirm_order'),
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              color: canPay && !state.isSubmitting
                                  ? Colors.white
                                  : const Color(0xFF2B2B2B),
                            ),
                          ),
                          // Cash is paid at pick-up: nothing is charged here.
                          if (selected == 'carte') ...[
                            const SizedBox(width: 4),
                            PriceFormat.text(
                              PriceFormat.dh(state.dueAmount),
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                color: canPay && !state.isSubmitting
                                    ? Colors.white
                                    : const Color(0xFF2B2B2B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
