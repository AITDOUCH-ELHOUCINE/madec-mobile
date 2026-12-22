import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';

abstract class AuthRepository {
  Future<AuthUserEntity> login({
    required String matricule,
    required String password,
  });

  Future<AuthUserEntity?> getCurrentUser();
  Future<AuthUserEntity> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  });

  Future<PlafondEntity> getPlafond();

  Future<void> logout();
  Future<bool> resetPassword(String email, {String? userLogin});
  Future<void> confirmResetPassword({
    required String token,
    required String newPassword,
  });
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<bool> isAuthenticated();
}
