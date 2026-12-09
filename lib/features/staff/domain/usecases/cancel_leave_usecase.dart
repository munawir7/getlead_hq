import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

/// Cancel one of my leave requests. Like the web, only a pending request can
/// be cancelled (approved and rejected rows have no Cancel action).
class CancelLeaveUseCase {
  final StaffRepository repository;

  const CancelLeaveUseCase(this.repository);

  Future<void> call(LeaveRequestEntity request) {
    if (request.status != LeaveStatus.pending) {
      throw const AppException(AppStrings.onlyPendingCanBeCancelled);
    }
    return repository.cancelLeave(request.id);
  }
}
