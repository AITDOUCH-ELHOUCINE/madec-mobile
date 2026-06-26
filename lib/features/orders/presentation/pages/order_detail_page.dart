import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';
import 'package:my_madec/features/orders/presentation/cubit/order_detail_cubit.dart';
import 'package:my_madec/features/orders/presentation/widgets/order_detail_body.dart';

/// MOB-28 — Order detail with Figma tracking layout.
class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderDetailCubit(ServiceLocator.ordersRepository)
        ..load(orderId),
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Column(
              children: [
                _OrderDetailHeaderShell(onBack: () => _goBack(context)),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          if (state.errorMessage != null) {
            return Column(
              children: [
                _OrderDetailHeaderShell(onBack: () => _goBack(context)),
                Expanded(
                  child: FriendlyErrorView(
                    message: state.errorMessage!,
                    onRetry: () => context.read<OrderDetailCubit>().reload(),
                  ),
                ),
              ],
            );
          }

          if (state.order == null) {
            return Column(
              children: [
                _OrderDetailHeaderShell(onBack: () => _goBack(context)),
                Expanded(
                  child: Center(
                    child: Text(strings.get('order_not_found')),
                  ),
                ),
              ],
            );
          }

          return OrderDetailBody(
            order: state.order!,
            lines: state.lines,
            strings: strings,
            onBack: () => _goBack(context),
          );
        },
      ),
    );
  }
}

class _OrderDetailHeaderShell extends StatelessWidget {
  const _OrderDetailHeaderShell({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_suive_commande.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8F8).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(48),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFF00578F),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
