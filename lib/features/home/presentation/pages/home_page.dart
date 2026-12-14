import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/utils/bloc_refresh.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/widgets/app_header.dart';
import 'package:my_madec/core/widgets/plafond_blocked_banner.dart';
import 'package:my_madec/core/widgets/async_state_view.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';
import 'package:my_madec/features/home/presentation/bloc/home_bloc.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/features/home/presentation/bloc/home_state.dart';
import 'package:my_madec/features/home/presentation/widgets/home_slider.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:my_madec/features/home/presentation/widgets/recent_orders_section.dart';
import 'package:my_madec/features/home/presentation/widgets/home_promotions_section.dart';
import 'package:my_madec/features/home/presentation/widgets/home_liquidations_section.dart';
import 'package:my_madec/features/home/presentation/widgets/nouveautes_section.dart';
import 'package:my_madec/features/home/presentation/widgets/achats_frequents_section.dart';
import 'package:my_madec/features/home/presentation/widgets/categories_section.dart';
import 'package:my_madec/shared/adapters/category_ui_adapter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Coming back to the tab keeps what is on screen and refreshes behind it.
      final bloc = context.read<HomeBloc>();
      bloc.add(HomeLoadRequested(silent: bloc.state.data != null));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeBloc, HomeState>(
      listenWhen: (previous, current) =>
          current.data != null && previous.data == null,
      listener: (context, _) {
        context
            .read<CategoriesBloc>()
            .add(const CategoriesLoadRequested(silent: true));
        context
            .read<NotificationsBloc>()
            .add(const NotificationsLoadRequested(silent: true));
      },
      child: BlocListener<CategoriesBloc, CategoriesState>(
        listenWhen: (previous, current) =>
            previous.categories != current.categories,
        listener: (context, state) {
          for (final category in state.rootCategories) {
            CategoryGridImage.precache(context, category.image);
          }
        },
        child: ListenableBuilder(
        listenable: CartService.instance.plafondRemainingNotifier,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: context.appColors.background,
            appBar: AppHeader(
              showBackArrow: false,
              showNotifications: false,
              onSearchPressed: () => context.push('/search'),
            ),
            body: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                return AsyncStateView(
                  isLoading: state.isLoading,
                  errorMessage: state.errorMessage,
                  isEmpty: state.data == null,
                  onRetry: () =>
                      context.read<HomeBloc>().add(HomeLoadRequested()),
                  contentBuilder: (_) {
                    final data = state.data!;
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        final homeBloc = context.read<HomeBloc>();
                        final notifBloc = context.read<NotificationsBloc>();
                        await refreshBloc(
                          homeBloc,
                          () => homeBloc
                              .add(const HomeLoadRequested(silent: true)),
                        );
                        await refreshBloc(
                          notifBloc,
                          () => notifBloc.add(
                              const NotificationsLoadRequested(silent: true)),
                        );
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        children: [
                          const PlafondBlockedBanner(),
                          const SizedBox(height: 8),
                          HomeSlider(banners: data.banners),
                          RecentOrdersSection(orders: data.recentOrders),
                          HomePromotionsSection(
                            products: data.promotions.map(toMockProduct).toList(),
                          ),
                          HomeLiquidationsSection(
                            products:
                                data.liquidations.map(toMockProduct).toList(),
                          ),
                          NouveautesSection(
                            products:
                                data.newArrivals.map(toMockProduct).toList(),
                          ),
                          AchatsFrequentsSection(
                            products: data.frequentPurchases
                                .map(toMockProduct)
                                .toList(),
                          ),
                          CategoriesSection(
                            categories: data.categories
                                .where((c) => c.isRoot)
                                .map(toMockCategory)
                                .toList(),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      ),
    );
  }
}
