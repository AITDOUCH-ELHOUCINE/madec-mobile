import 'dart:async';

import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/core/security/jwt_manager.dart';

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required Dio dio,
    required JwtManager jwtManager,
  })  : _dio = dio,
        _jwtManager = jwtManager;

  final Dio _dio;
  final JwtManager _jwtManager;
  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;
    final isAuthRoute = path.contains('/auth/login') ||
        path.contains('/auth/refresh') ||
        path.contains('/auth/reset-password');

    // A request is replayed once only: a second 401 is its real answer.
    if (err.response?.statusCode != 401 ||
        isAuthRoute ||
        err.requestOptions.extra['retried'] == true) {
      return handler.next(err);
    }

    try {
      final access = await _refreshAccessToken();
      if (access == null || access.isEmpty) {
        await _jwtManager.clearTokens();
        return handler.next(err);
      }

      final req = err.requestOptions;
      req.headers['Authorization'] = 'Bearer $access';
      req.extra['retried'] = true;
      final cloned = await _dio.fetch(req);
      return handler.resolve(cloned);
    } on DioException catch (retryError) {
      // The new token works or not, the session itself was refreshed.
      return handler.next(retryError);
    } catch (_) {
      await _jwtManager.clearTokens();
      return handler.next(err);
    }
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _jwtManager.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final tokenResp = await _dio.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
      );
      final data = tokenResp.data as Map<String, dynamic>;
      final access =
          (data['data']?['access_token'] ?? data['access_token']) as String?;
      final newRefresh =
          (data['data']?['refresh_token'] ?? data['refresh_token']) as String?;

      if (access == null || access.isEmpty) {
        completer.complete(null);
        return null;
      }

      await _jwtManager.saveTokens(
        accessToken: access,
        refreshToken: newRefresh ?? refreshToken,
      );
      completer.complete(access);
      return access;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }
}
