import 'package:dio/dio.dart';
import 'package:my_madec/core/models/app_update_config.dart';

class AppUpdateRemoteDataSource {
  AppUpdateRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AppUpdateConfig> fetchPolicy() async {
    final response = await _dio.get<Map<String, dynamic>>('/mobile/app-update');
    return AppUpdateConfig.fromJson(response.data ?? {});
  }
}
