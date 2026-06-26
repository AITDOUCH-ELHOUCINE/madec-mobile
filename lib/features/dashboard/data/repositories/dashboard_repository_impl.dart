import 'package:my_madec/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:my_madec/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required DashboardRemoteDataSource remote}) : _remote = remote;
  final DashboardRemoteDataSource _remote;

  @override
  Future<DashboardEntity> getDashboard() => _remote.getDashboard();
}
