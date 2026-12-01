import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/app_locale.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/locale_cubit.dart';
import 'package:my_madec/core/theme/app_theme.dart';
import 'package:my_madec/core/theme/theme_cubit.dart';
import 'package:my_madec/core/widgets/app_update_gate.dart';
import 'package:my_madec/core/widgets/app_lifecycle_sync.dart';
import 'package:my_madec/core/widgets/offline_overlay.dart';
import 'package:my_madec/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:my_madec/features/auth/presentation/pages/login_page.dart';
import 'package:my_madec/features/auth/presentation/pages/reset_password_page.dart';
import 'package:my_madec/features/auth/presentation/pages/welcome_page.dart';
import 'package:my_madec/features/brands/presentation/pages/brand_detail_page.dart';
import 'package:my_madec/features/brands/presentation/pages/brands_page.dart';
import 'package:my_madec/features/cart/presentation/pages/cart_page.dart';
import 'package:my_madec/features/categories/presentation/pages/categories_page.dart';
import 'package:my_madec/features/categories/presentation/pages/category_detail_page.dart';
import 'package:my_madec/features/checkout/presentation/pages/checkout_page.dart';
import 'package:my_madec/features/checkout/presentation/pages/thank_you_page.dart';
import 'package:my_madec/features/home/presentation/pages/main_shell_page.dart';
import 'package:my_madec/features/home/presentation/pages/home_page.dart';
import 'package:my_madec/features/orders/presentation/pages/order_detail_page.dart';
import 'package:my_madec/features/orders/presentation/pages/order_history_page.dart';
import 'package:my_madec/features/orders/presentation/pages/order_tracking_page.dart';
import 'package:my_madec/features/payments/presentation/pages/add_card_page.dart';
import 'package:my_madec/features/payments/presentation/pages/payment_methods_page.dart';
import 'package:my_madec/features/products/presentation/pages/product_detail_page.dart';
import 'package:my_madec/features/profile/presentation/pages/change_password_page.dart';
import 'package:my_madec/features/profile/presentation/pages/profile_page.dart';
import 'package:my_madec/features/profile/presentation/pages/personal_info_page.dart';
import 'package:my_madec/features/profile/presentation/pages/edit_phone_page.dart';
import 'package:my_madec/features/profile/presentation/pages/verify_phone_page.dart';
import 'package:my_madec/features/profile/presentation/pages/new_phone_page.dart';
import 'package:my_madec/features/liquidations/presentation/pages/liquidations_page.dart';
import 'package:my_madec/features/search/presentation/pages/search_page.dart';
import 'package:my_madec/features/promotions/presentation/pages/promotions_page.dart';
import 'package:my_madec/features/notifications/presentation/pages/notifications_page.dart';
import 'package:my_madec/core/security/order_id_validator.dart';
import 'package:my_madec/core/services/deep_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.assertSecureForRelease();
  ServiceLocator.init();
  await ServiceLocator.connectivityService.ready;
  await ServiceLocator.initTheme();
  await ServiceLocator.initLocale();
  runApp(const MyMadecApp());
}

class MyMadecApp extends StatefulWidget {
  const MyMadecApp({super.key});

  @override
  State<MyMadecApp> createState() => _MyMadecAppState();
}

class _MyMadecAppState extends State<MyMadecApp> {
  late final GoRouter _router;
  late final DeepLinkService _deepLinks;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter();
    _deepLinks = DeepLinkService()..setRouter(_router);
    ServiceLocator.pushNotificationService.setRouter(_router);
    unawaited(_deepLinks.start());
  }

  @override
  void dispose() {
    unawaited(_deepLinks.dispose());
    ServiceLocator.connectivityService.dispose();
    ServiceLocator.pushNotificationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: ServiceLocator.themeCubit),
        BlocProvider.value(value: ServiceLocator.localeCubit),
        BlocProvider(create: (_) => ServiceLocator.createAuthBloc()),
        BlocProvider(create: (_) => ServiceLocator.createCartBloc()),
        BlocProvider(create: (_) => ServiceLocator.createHomeBloc()),
        BlocProvider(create: (_) => ServiceLocator.createCategoriesBloc()),
        BlocProvider(create: (_) => ServiceLocator.createOrdersBloc()),
        BlocProvider(create: (_) => ServiceLocator.createCheckoutBloc()),
        BlocProvider(create: (_) => ServiceLocator.createNotificationsBloc()),
      ],
      child: BlocBuilder<LocaleCubit, AppLocaleState>(
        builder: (context, localeState) {
          return AppStringsScope(
            strings: localeState.strings,
            child: AppUpdateGate(
              child: AppLifecycleSync(
                child: BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    return MaterialApp.router(
                      title: localeState.strings.get('app_name'),
                      debugShowCheckedModeBanner: false,
                      theme: AppTheme.light(),
                      darkTheme: AppTheme.dark(),
                      themeMode: themeMode,
                      locale: localeState.locale,
                      supportedLocales: AppLocale.supported,
                      localizationsDelegates: const [
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                      routerConfig: _router,
                      builder: (context, child) {
                        return Directionality(
                          textDirection:
                              AppLocale.textDirection(localeState.locale),
                          child: OfflineOverlay(
                            connectivity: ServiceLocator.connectivityService,
                            child: child ?? const SizedBox.shrink(),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

GoRouter _buildRouter() {
  return GoRouter(
  initialLocation: '/welcome',
  redirect: (context, state) async {
    final isLoggedIn = await ServiceLocator.checkAuthStatusUseCase();
    final uri = state.uri;
    final path = uri.path;
    final host = uri.host;
    final token = uri.queryParameters['token'];

    // Custom scheme mymadec://reset-password?token=... → host is path segment.
    if (host == 'reset-password') {
      final dest = (token != null && token.isNotEmpty)
          ? '/reset-password?token=${Uri.encodeComponent(token)}'
          : '/reset-password';
      if (path != '/reset-password') return dest;
    }

    final isResetPassword =
        path == '/reset-password' || host == 'reset-password';
    final isPublic = path == '/welcome' ||
        path == '/login' ||
        path == '/forgot-password' ||
        isResetPassword;

    if (!isLoggedIn && !isPublic) return '/welcome';
    if (isLoggedIn && (path == '/welcome' || path == '/login')) return '/home';
    if (path == '/') return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomePage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => ResetPasswordPage(
        initialToken: state.uri.queryParameters['token'],
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShellPage(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: 'products/:id',
              builder: (context, state) => const ProductDetailPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/catalogue',
          builder: (context, state) => const CategoriesPage(),
          routes: [
            GoRoute(
              path: 'categories/:id',
              builder: (context, state) => const CategoryDetailPage(),
            ),
            GoRoute(
              path: 'brands',
              builder: (context, state) => const BrandsPage(),
            ),
            GoRoute(
              path: 'brands/:id',
              builder: (context, state) {
                final id =
                    int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                final extra = state.extra;
                if (extra is ({int id, String code, String label})) {
                  return BrandDetailPage(
                    brandId: id,
                    brandCode: extra.code,
                    brandLabel: extra.label,
                  );
                }
                return BrandDetailPage(brandId: id);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/promotions',
          builder: (context, state) => const PromotionsPage(),
        ),
        GoRoute(
          path: '/liquidations',
          builder: (context, state) => const LiquidationsPage(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsPage(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchPage(),
          routes: [
            GoRoute(
              path: 'products/:id',
              builder: (context, state) => const ProductDetailPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/cart',
          builder: (context, state) => const CartPage(),
          routes: [
            GoRoute(
              path: 'checkout',
              builder: (context, state) => const CheckoutPage(),
              routes: [
                GoRoute(
                  path: 'success',
                  builder: (context, state) => const ThankYouPage(),
                ),
                GoRoute(
                  path: 'tracking',
                  builder: (context, state) => const OrderTrackingPage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
          routes: [
            GoRoute(
              path: 'info',
              builder: (context, state) => const PersonalInfoPage(),
            ),
            GoRoute(
              path: 'change-password',
              builder: (context, state) => const ChangePasswordPage(),
            ),
            GoRoute(
              path: 'edit-phone',
              builder: (context, state) => const EditPhonePage(),
            ),
            GoRoute(
              path: 'verify-phone',
              builder: (context, state) => VerifyPhonePage(
                phone: state.extra as String?,
              ),
            ),
            GoRoute(
              path: 'new-phone',
              builder: (context, state) => const NewPhonePage(),
            ),
            GoRoute(
              path: 'orders',
              builder: (context, state) => const OrderHistoryPage(),
            ),
            GoRoute(
              path: 'orders/:id',
              builder: (context, state) {
                final orderId =
                    OrderIdValidator.tryParse(state.pathParameters['id']);
                if (orderId == null) {
                  return const OrderHistoryPage();
                }
                return OrderDetailPage(orderId: orderId);
              },
            ),
            GoRoute(
              path: 'cards',
              builder: (context, state) => const PaymentMethodsPage(),
            ),
            GoRoute(
              path: 'cards/add',
              builder: (context, state) => const AddCardPage(),
            ),
          ],
        ),
      ],
    ),
  ],
  );
}
