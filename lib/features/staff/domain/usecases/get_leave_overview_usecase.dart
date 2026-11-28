import '../entities/leave_balance_entity.dart';
import '../entities/leave_request_entity.dart';
import '../repositories/staff_repository.dart';

class LeaveOverview {
  final List<LeaveBalanceEntity> balances;
  final List<LeaveRequestEntity> requests;

  const LeaveOverview({required this.balances, required this.requests});
}

/// Loads leave balances and leave requests together (in parallel).
class GetLeaveOverviewUseCase {
  final StaffRepository repository;

  const GetLeaveOverviewUseCase(this.repository);

  Future<LeaveOverview> call() async {
    final results = await Future.wait([
      repository.getLeaveBalances(),
      repository.getLeaveRequests(),
    ]);
    return LeaveOverview(
      balances: results[0] as List<LeaveBalanceEntity>,
      requests: results[1] as List<LeaveRequestEntity>,
    );
  }
}
