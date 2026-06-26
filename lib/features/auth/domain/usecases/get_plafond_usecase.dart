import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:my_madec/features/auth/domain/repositories/auth_repository.dart';

class GetPlafondUseCase {
  const GetPlafondUseCase(this._repository);

  final AuthRepository _repository;

  Future<PlafondEntity> call() => _repository.getPlafond();
}
