import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_locale.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/locale_cubit.dart';
import 'package:my_madec/core/network/api_client.dart';
import 'package:my_madec/core/network/auth_interceptor.dart';
import 'package:my_madec/core/network/refresh_token_interceptor.dart';
import 'package:my_madec/core/security/jwt_manager.dart';
import 'package:my_madec/core/security/saved_credentials_service.dart';
import 'package:my_madec/core/security/secure_storage_service.dart';
import 'package:my_madec/core/data/datasources/app_update_remote_datasource.dart';
import 'package:my_madec/core/services/app_update_service.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/services/app_badge_service.dart';
import 'package:my_madec/core/services/connectivity_service.dart';
import 'package:my_madec/core/services/fcm_token_service.dart';
import 'package:my_madec/core/services/local_notification_service.dart';
import 'package:my_madec/core/services/push_notification_service.dart';
import 'package:my_madec/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:my_madec/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_madec/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/confirm_reset_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/get_plafond_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/logout_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/update_profile_usecase.dart';
import 'package:my_madec/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:my_madec/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:my_madec/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:my_madec/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:my_madec/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:my_madec/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_event.dart';
import 'package:my_madec/features/categories/data/datasources/catalog_remote_datasource.dart';
import 'package:my_madec/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:my_madec/features/categories/domain/repositories/categories_repository.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/checkout/data/datasources/payment_remote_datasource.dart';
import 'package:my_madec/features/payments/data/datasources/cards_remote_datasource.dart';
import 'package:my_madec/features/payments/core/saved_cards_service.dart';
import 'package:my_madec/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:my_madec/core/theme/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_madec/features/brands/data/repositories/brands_repository_impl.dart';
import 'package:my_madec/features/home/data/repositories/home_repository_impl.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/home/presentation/bloc/home_bloc.dart';
import 'package:my_madec/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:my_madec/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:my_madec/features/orders/domain/repositories/orders_repository.dart';
import 'package:my_madec/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:my_madec/features/products/data/datasources/products_remote_datasource.dart';
import 'package:my_madec/features/products/data/repositories/products_repository_impl.dart';
import 'package:my_madec/features/products/domain/repositories/products_repository.dart';

class ServiceLocator {
  ServiceLocator._();

  static final SecureStorageService secureStorage =
      SecureStorageService(createSecureStorage());
  static final SavedCredentialsService savedCredentialsService =
      SavedCredentialsService(secureStorage);
  static final JwtManager jwtManager = JwtManager(secureStorage);
  static final ApiClient _apiClient = ApiClient();
  static final Dio dio = _apiClient.dio
    ..interceptors.add(AuthInterceptor(jwtManager))
    ..interceptors.add(
      RefreshTokenInterceptor(dio: _apiClient.dio, jwtManager: jwtManager),
    );

  static final AuthRemoteDataSource authRemoteDataSource =
      AuthRemoteDataSource(dio);
  static final AuthRepository authRepository = AuthRepositoryImpl(
    remote: authRemoteDataSource,
    jwtManager: jwtManager,
  );

  static final LoginUseCase loginUseCase = LoginUseCase(authRepository);
  static final LogoutUseCase logoutUseCase = LogoutUseCase(authRepository);
  static final ForgotPasswordUseCase forgotPasswordUseCase =
      ForgotPasswordUseCase(authRepository);
  static final ConfirmResetPasswordUseCase confirmResetPasswordUseCase =
      ConfirmResetPasswordUseCase(authRepository);
  static final CheckAuthStatusUseCase checkAuthStatusUseCase =
      CheckAuthStatusUseCase(authRepository);
  static final GetCurrentUserUseCase getCurrentUserUseCase =
      GetCurrentUserUseCase(authRepository);
  static final ChangePasswordUseCase changePasswordUseCase =
      ChangePasswordUseCase(authRepository);
  static final GetPlafondUseCase getPlafondUseCase =
      GetPlafondUseCase(authRepository);
  static final UpdateProfileUseCase updateProfileUseCase =
      UpdateProfileUseCase(authRepository);

  static final DashboardRemoteDataSource dashboardRemoteDataSource =
      DashboardRemoteDataSource(dio);
  static final DashboardRepository dashboardRepository =
      DashboardRepositoryImpl(remote: dashboardRemoteDataSource);

  static final NotificationsRemoteDataSource notificationsRemoteDataSource =
      NotificationsRemoteDataSource(dio);
  static final NotificationsRepository notificationsRepository =
      NotificationsRepositoryImpl(remote: notificationsRemoteDataSource);

  static final CatalogRemoteDataSource catalogRemoteDataSource =
      CatalogRemoteDataSource(dio);
  static final ProductsRemoteDataSource productsRemoteDataSource =
      ProductsRemoteDataSource(dio);
  static final ProductsRepository productsRepository = ProductsRepositoryImpl(
    remote: productsRemoteDataSource,
  );
  static final CategoriesRepository categoriesRepository =
      CategoriesRepositoryImpl(
    catalog: catalogRemoteDataSource,
    products: productsRemoteDataSource,
  );
  static final BrandsRepositoryImpl brandsRepository = BrandsRepositoryImpl(
    catalog: catalogRemoteDataSource,
  );
  static final OrdersRemoteDataSource ordersRemoteDataSource =
      OrdersRemoteDataSource(dio);
  static final OrdersRepository ordersRepository = OrdersRepositoryImpl(
    remote: ordersRemoteDataSource,
  );
  static final PaymentRemoteDataSource paymentRemoteDataSource =
      PaymentRemoteDataSource(dio);
  static final CardsRemoteDataSource cardsRemoteDataSource =
      CardsRemoteDataSource(dio);

  static final HomeRepository homeRepository = HomeRepositoryImpl(
    dashboardRepository: dashboardRepository,
    categoriesRepository: categoriesRepository,
    productsRepository: productsRepository,
    ordersRepository: ordersRepository,
  );

  static final CartRepository cartRepository = CartRepository();

  static final ConnectivityService connectivityService = ConnectivityService();
  static final FcmTokenService fcmTokenService = FcmTokenService(dio);
  static final AppBadgeService appBadgeService = AppBadgeService();
  static final LocalNotificationService localNotificationService =
      LocalNotificationService();
  static final PushNotificationService pushNotificationService =
      PushNotificationService(
    fcmTokenService: fcmTokenService,
    localNotifications: localNotificationService,
    appBadgeService: appBadgeService,
  );

  static final AppUpdateRemoteDataSource appUpdateRemoteDataSource =
      AppUpdateRemoteDataSource(dio);
  static final AppUpdateService appUpdateService =
      AppUpdateService(remote: appUpdateRemoteDataSource);

  static AuthBloc createAuthBloc() => AuthBloc(
        checkAuthStatusUseCase: checkAuthStatusUseCase,
        loginUseCase: loginUseCase,
        logoutUseCase: logoutUseCase,
        forgotPasswordUseCase: forgotPasswordUseCase,
        confirmResetPasswordUseCase: confirmResetPasswordUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
        changePasswordUseCase: changePasswordUseCase,
        updateProfileUseCase: updateProfileUseCase,
        getPlafondUseCase: getPlafondUseCase,
        beforeLogout: () => pushNotificationService.clearToken(),
      )..add(AuthCheckRequested());

  static NotificationsBloc createNotificationsBloc() =>
      NotificationsBloc(notificationsRepository);

  static CartBloc createCartBloc() => CartBloc(cartRepository)..add(CartStarted());

  static HomeBloc createHomeBloc() => HomeBloc(
        homeRepository,
        getPlafondUseCase: getPlafondUseCase,
      );

  static CategoriesBloc createCategoriesBloc() => CategoriesBloc(categoriesRepository);

  static OrdersBloc createOrdersBloc() => OrdersBloc(ordersRepository);

  static CheckoutBloc createCheckoutBloc() => CheckoutBloc(
        ordersRepository: ordersRepository,
        cartRepository: cartRepository,
        paymentRemoteDataSource: paymentRemoteDataSource,
        getPlafondUseCase: getPlafondUseCase,
      );

  static late ThemeCubit themeCubit;
  static late LocaleCubit localeCubit;

  static Future<void> initTheme() async {
    themeCubit = ThemeCubit();
    await themeCubit.load();
  }

  static Future<void> initLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('app_locale') ?? AppLocale.defaultLocale.languageCode;
    final locale = Locale(code);
    final strings = await AppStrings.load(locale: locale);
    localeCubit = LocaleCubit.withState(
      AppLocaleState(locale: locale, strings: strings),
    );
  }

  static void init() {
    CartService.bind(cartRepository);
    SavedCardsService.instance.bind(cardsRemoteDataSource);
  }
}
