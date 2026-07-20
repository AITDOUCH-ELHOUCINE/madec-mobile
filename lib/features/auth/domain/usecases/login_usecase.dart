import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<AuthUserEntity> call({
    required String matricule,
    required String password,
  }) {
    return _repository.login(matricule: matricule, password: password);
  }
}
