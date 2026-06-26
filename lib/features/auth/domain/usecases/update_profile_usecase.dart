import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUserEntity> call({
    String? firstName,
    String? lastName,
    String? phone,
  }) =>
      _repository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
}
