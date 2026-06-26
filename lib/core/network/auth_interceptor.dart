import 'package:dio/dio.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/security/jwt_manager.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._jwtManager);

  final JwtManager _jwtManager;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _jwtManager.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept-Language'] = AppStrings.currentLocale.languageCode;
    handler.next(options);
  }
}

