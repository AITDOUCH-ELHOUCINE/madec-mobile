import 'package:dio/dio.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/network/secure_http_client.dart';

class ApiClient {
  ApiClient({List<Interceptor>? interceptors}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
      ),
    );
    SecureHttpClient.configure(_dio);
    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
    }
  }

  late final Dio _dio;

  Dio get dio => _dio;
}
