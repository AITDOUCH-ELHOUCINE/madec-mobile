import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';

class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);
  final AuthRepository _repository;
  Future<void> call(String email) => _repository.resetPassword(email);
}
