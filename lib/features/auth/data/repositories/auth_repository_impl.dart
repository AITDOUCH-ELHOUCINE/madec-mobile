import 'package:my_madec/core/security/jwt_manager.dart';
import 'package:my_madec/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required JwtManager jwtManager,
  })  : _remote = remote,
        _jwtManager = jwtManager;

  final AuthRemoteDataSource _remote;
  final JwtManager _jwtManager;
  AuthUserEntity? _cachedUser;

  @override
  Future<bool> resetPassword(String email, {String? userLogin}) =>
      _remote.resetPasswordRequest(email, userLogin: userLogin);

  @override
  Future<void> confirmResetPassword({
    required String token,
    required String newPassword,
  }) =>
      _remote.resetPasswordConfirm(token: token, newPassword: newPassword);

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  @override
  Future<bool> isAuthenticated() async {
    final token = await _jwtManager.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<AuthUserEntity> login({
    required String matricule,
    required String password,
  }) async {
    final response =
        await _remote.login(matricule: matricule, password: password);
    await _jwtManager.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    final user = (await _remote.getMe()).toEntity();
    _cachedUser = user;
    return user;
  }

  @override
  Future<AuthUserEntity?> getCurrentUser() async {
    if (!await isAuthenticated()) return null;
    try {
      final user = (await _remote.getMe()).toEntity();
      _cachedUser = user;
      return user;
    } catch (_) {
      return _cachedUser;
    }
  }

  @override
  Future<AuthUserEntity> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    final user = (await _remote.updateMe({
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (phone != null) 'phone': phone,
    })).toEntity();
    _cachedUser = user;
    return user;
  }

  @override
  Future<PlafondEntity> getPlafond() async {
    final json = await _remote.getPlafond();
    return PlafondEntity.fromJson(json);
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Offline or expired session: the local logout must still happen.
    } finally {
      await _jwtManager.clearTokens();
      // The remembered login stays: it belongs to "Se souvenir de moi".
      _cachedUser = null;
    }
  }
}
