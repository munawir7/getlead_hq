import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

/// Business rules for a leave request:
/// - reason is optional (sent empty when not given)
/// - to date cannot be before from date
/// - cannot ask for more days than the remaining balance (when known)
class ApplyLeaveUseCase {
  final StaffRepository repository;

  const ApplyLeaveUseCase(this.repository);

  Future<void> call({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
    LeaveBalanceEntity? balance,
  }) {
    final cleanReason = reason.trim();
    if (toDate.isBefore(DateTime(fromDate.year, fromDate.month, fromDate.day))) {
      throw const AppException(AppStrings.toBeforeFrom);
    }
    final days = leaveDaysBetween(fromDate, toDate);
    if (balance != null && days > balance.remaining) {
      throw AppException(AppStrings.notEnoughLeave(balance.remaining, balance.label.toLowerCase()));
    }

    return repository.applyLeave(
      leaveType: leaveType,
      fromDate: fromDate,
      toDate: toDate,
      reason: cleanReason,
    );
  }
}
