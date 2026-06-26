import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/utils/bloc_refresh.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_event.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_state.dart';
import 'package:my_madec/features/orders/presentation/widgets/order_history_card.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(const OrdersLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.s;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F8F8),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF8F8F8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: AppColors.primary, size: 20),
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: Text(
          strings.get('order_history_title'),
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: state.orders.isEmpty,
            onRetry: () =>
                context.read<OrdersBloc>().add(const OrdersLoadRequested()),
            emptyMessage: strings.get('order_empty'),
            contentBuilder: (_) {
              final bloc = context.read<OrdersBloc>();
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => refreshBloc(
                  bloc,
                  () => bloc.add(const OrdersLoadRequested(silent: true)),
                ),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: state.orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final order = state.orders[index];
                    return OrderHistoryCard(order: order, strings: strings);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
