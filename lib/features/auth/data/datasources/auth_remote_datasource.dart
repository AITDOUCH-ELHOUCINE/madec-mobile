import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/features/auth/data/models/auth_response_model.dart';
import 'package:my_madec/features/auth/data/models/user_response_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<AuthResponseModel> login({
    required String matricule,
    required String password,
  }) async {
    // UI = Login (USER_LOGIN). L'API exige encore la clé JSON `matricule`
    // (valeur = user_login). On envoie aussi user_login pour la migration BE.
    final response = await _dio.post(
      ApiEndpoints.login,
      data: {
        'matricule': matricule,
        'user_login': matricule,
        'login': matricule,
        'password': password,
      },
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<UserResponseModel> getMe() async {
    final response = await _dio.get(ApiEndpoints.usersMe);
    return UserResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<UserResponseModel> updateMe(Map<String, dynamic> data) async {
    final response = await _dio.put(ApiEndpoints.usersMe, data: data);
    return UserResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getPlafond() async {
    final response = await _dio.get(ApiEndpoints.usersMePlafond);
    return response.data as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _dio.post(ApiEndpoints.logout);
  }

  /// Returns true when several accounts share [email]: nothing was sent and the
  /// request must be repeated with [userLogin].
  Future<bool> resetPasswordRequest(String email, {String? userLogin}) async {
    final response = await _dio.post(
      ApiEndpoints.resetPasswordRequest,
      data: {
        'email': email,
        'supports_login_prompt': true,
        if (userLogin != null && userLogin.isNotEmpty) 'user_login': userLogin,
      },
    );
    final data = response.data;
    return data is Map && data['requires_login'] == true;
  }

  Future<void> resetPasswordConfirm({
    required String token,
    required String newPassword,
  }) async {
    await _dio.post(
      ApiEndpoints.resetPasswordConfirm,
      data: {
        'token': token,
        'new_password': newPassword,
      },
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.post(
      ApiEndpoints.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }
}
