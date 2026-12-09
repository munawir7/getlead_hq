import 'package:getlead_hq/features/staff/data/datasources/staff_datasource.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

class StaffRepositoryImpl implements StaffRepository {
  final StaffDatasource datasource;

  const StaffRepositoryImpl(this.datasource);

  @override
  Future<StaffProfileEntity> getMyProfile() => datasource.getMyProfile();

  @override
  Future<List<LeaveBalanceEntity>> getLeaveBalances() => datasource.getLeaveBalances();

  @override
  Future<List<LeaveRequestEntity>> getLeaveRequests() async {
    final requests = [...await datasource.getLeaveRequests()];
    requests.sort((a, b) => b.fromDate.compareTo(a.fromDate));
    return requests;
  }

  @override
  Future<List<int>> getYearlyLeaveDays(int year) => datasource.getYearlyLeaveDays(year);

  @override
  Future<void> changePin({required String newPin}) => datasource.changePin(newPin: newPin);

  @override
  Future<void> applyLeave({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) {
    return datasource.applyLeave(
      leaveType: leaveType,
      fromDate: fromDate,
      toDate: toDate,
      reason: reason,
    );
  }

  @override
  Future<void> cancelLeave(int id) => datasource.cancelLeave(id);
}
