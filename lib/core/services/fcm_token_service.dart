import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';

/// MOB-34 — Registers and refreshes the device FCM token on the backend.
class FcmTokenService {
  FcmTokenService(this._dio);
  final Dio _dio;

  Future<void> registerToken(String token) async {
    await _dio.patch(
      ApiEndpoints.usersMeFcmToken,
      data: {'fcm_token': token},
    );
  }

  Future<void> clearToken() async {
    await _dio.patch(
      ApiEndpoints.usersMeFcmToken,
      data: {'fcm_token': null},
    );
  }
}
