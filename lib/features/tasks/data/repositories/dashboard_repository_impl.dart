import 'package:getlead_hq/features/tasks/data/datasources/dashboard_remote_datasource.dart';
import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository{
  final DashboardRemoteDatasource _remoteDatasource;

  DashboardRepositoryImpl(this._remoteDatasource);

  @override  
  Future<DashboardSummaryEntity> getMySummary(){
    return _remoteDatasource.getMySummary();

  }
}