import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';

class ConfirmResetPasswordUseCase {
  const ConfirmResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String token,
    required String newPassword,
  }) =>
      _repository.confirmResetPassword(
        token: token,
        newPassword: newPassword,
      );
}
