import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_datasource.dart';
import 'package:getlead_hq/features/staff/data/models/my_leaves_model.dart';
import 'package:getlead_hq/features/staff/data/models/staff_profile_model.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';

/// HR Staff Section from the live API.
///
/// Connected:
/// - `POST /api/auth/change-pin` (Change PIN)
/// - `GET /api/leaves/my?year=` (leave balances, my leave requests, leave chart)
/// - `POST /api/leaves` (apply for leave)
/// - `POST /api/leaves/{id}/cancel` (cancel a pending request)
/// - `GET /api/profile` (profile)
///
/// Everything in the Staff section is live; [fallback] is no longer used
/// (kept so a part can be switched back to sample data while testing).
class StaffApiDatasource implements StaffDatasource {
  final Dio dio;
  final StaffDatasource fallback;

  final DateTime Function() _now;

  /// Balances and requests come from the same request; when both are asked
  /// for at the same time (Leave screen), they share it. One per year.
  final Map<int, Future<MyLeavesModel>> _myLeaves = {};

  StaffApiDatasource(this.dio, {required this.fallback, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// `{"new_pin": "1234", "new_pin_confirmation": "1234"}`
  /// -> `{"ok": true, "message": "PIN changed successfully"}`.
  /// The two values are already checked to match in ChangePinUseCase.
  /// A `{"ok": false, "error": ...}` reply becomes an AppException in the
  /// Dio interceptor, so the server's reason is shown in the popup.
  @override
  Future<void> changePin({required String newPin}) {
    return safeApiCall(
      () => dio.post(
        ApiConstants.changePin,
        data: {'new_pin': newPin, 'new_pin_confirmation': newPin},
      ),
    );
  }

  /// `GET /api/leaves/my?year=2026`. The year is always sent: without it
  /// the server answers for 2025 (no leaves, full balances).
  Future<MyLeavesModel> _loadMyLeaves(int year) {
    return _myLeaves[year] ??=
        safeApiCall(() async {
          final response = await dio.get(ApiConstants.myLeaves, queryParameters: {'year': year});
          return MyLeavesModel.fromJson(response.data as Map<String, dynamic>);
        }).whenComplete(() {
          // A block body: returning the removed future would make this wait
          // for itself.
          _myLeaves.remove(year);
        });
  }

  int get _thisYear => _now().year;

  @override
  Future<List<LeaveBalanceEntity>> getLeaveBalances() async =>
      (await _loadMyLeaves(_thisYear)).balances;

  @override
  Future<List<LeaveRequestEntity>> getLeaveRequests() async =>
      (await _loadMyLeaves(_thisYear)).requests;

  /// Leave days per month of [year] for the dashboard chart, counted from my
  /// leave requests (approved and pending; rejected ones are not leave).
  /// A leave that crosses a month end counts in both months.
  @override
  Future<List<int>> getYearlyLeaveDays(int year) async {
    final perMonth = List.filled(12, 0);
    for (final leave in (await _loadMyLeaves(year)).requests) {
      if (leave.status == LeaveStatus.rejected) continue;
      for (
        var day = leave.fromDate;
        !day.isAfter(leave.toDate);
        day = DateTime(day.year, day.month, day.day + 1)
      ) {
        if (day.year == year) perMonth[day.month - 1]++;
      }
    }
    return perMonth;
  }

  /// `POST /api/leaves` with
  /// `{"leave_type": "Casual Leave", "from_date": "2026-12-02",
  ///   "to_date": "2026-12-05", "reason": "..."}`
  /// -> `{"ok": true, "message": "Leave request submitted", "leave": {...}}`.
  /// The rules (reason, dates, balance) are checked in ApplyLeaveUseCase;
  /// a refusal from the server is shown as it is.
  @override
  Future<void> applyLeave({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) {
    return safeApiCall(
      () => dio.post(
        ApiConstants.leaves,
        data: {
          'leave_type': leaveType,
          'from_date': toApiDate(fromDate),
          'to_date': toApiDate(toDate),
          'reason': reason,
        },
      ),
    );
  }

  /// `GET /api/profile` (see StaffProfileModel for the fields).
  @override
  Future<StaffProfileEntity> getMyProfile() {
    return safeApiCall(() async {
      final response = await dio.get(ApiConstants.profile);
      return StaffProfileModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// `POST /api/leaves/{id}/cancel`
  /// -> `{"ok": true, "message": "Leave request cancelled"}`.
  /// Only pending requests reach here (CancelLeaveUseCase); a refusal from
  /// the server (`{"ok": false, "error": ...}`) is shown as it is.
  @override
  Future<void> cancelLeave(int id) {
    return safeApiCall(() => dio.post(ApiConstants.cancelLeave(id)));
  }
}
