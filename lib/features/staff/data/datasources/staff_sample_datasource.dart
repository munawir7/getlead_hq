import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_datasource.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';

/// Temporary in-memory data so the Staff screens can be built and tested
/// before the HR API is connected. Name and role come from the real login;
/// everything else is placeholder data. Do not ship with this enabled.
class StaffSampleDatasource implements StaffDatasource {
  static const Duration _latency = Duration(milliseconds: 400);

  final TokenStorage _tokenStorage;
  final List<LeaveRequestEntity> _requests = [];
  int _nextId = 1;

  StaffSampleDatasource(this._tokenStorage);

  static const Map<String, String> _labels = {
    'annual': 'Annual Leave',
    'sick': 'Sick Leave',
    'casual': 'Casual Leave',
  };

  static const Map<String, int> _allowance = {'annual': 12, 'sick': 5, 'casual': 12};

  @override
  Future<StaffProfileEntity> getMyProfile() async {
    await Future.delayed(_latency);
    final name = await _tokenStorage.readStaffName() ?? '';
    final role = await _tokenStorage.readStaffRole() ?? '';

    return StaffProfileEntity(
      name: name,
      designation: role,
      employeeId: 'GL 000',
      department: 'Development',
      joinedDate: DateTime(2026, 10, 1),
      email: 'staff@example.com',
      phone: '91 0000000000',
      dateOfBirth: null,
      gender: '',
    );
  }

  @override
  Future<List<LeaveBalanceEntity>> getLeaveBalances() async {
    await Future.delayed(_latency);
    return _allowance.entries.map((entry) {
      final used = _requests
          .where((r) => r.leaveType == entry.key && r.status == LeaveStatus.approved)
          .fold<int>(0, (sum, r) => sum + r.days);
      return LeaveBalanceEntity(
        type: entry.key,
        label: _labels[entry.key]!,
        used: used,
        total: entry.value,
      );
    }).toList();
  }

  @override
  Future<List<LeaveRequestEntity>> getLeaveRequests() async {
    await Future.delayed(_latency);
    return List.unmodifiable(_requests.reversed);
  }

  @override
  Future<List<int>> getYearlyLeaveDays(int year) async {
    await Future.delayed(_latency);
    final perMonth = List<int>.filled(12, 0);
    for (final r in _requests.where((r) => r.status == LeaveStatus.approved)) {
      // Count each approved leave day in the month it falls in.
      for (var d = r.fromDate; !d.isAfter(r.toDate); d = d.add(const Duration(days: 1))) {
        if (d.year == year) perMonth[d.month - 1]++;
      }
    }
    return perMonth;
  }

  /// Sample only (tests): pretends the server saved it. The app uses
  /// StaffApiDatasource, which calls POST /auth/change-pin.
  @override
  Future<void> changePin({required String newPin}) async {
    await Future.delayed(_latency);
  }

  @override
  Future<void> applyLeave({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) async {
    await Future.delayed(_latency);
    _requests.add(
      LeaveRequestEntity(
        id: _nextId++,
        leaveType: leaveType,
        leaveLabel: _labels[leaveType] ?? leaveType,
        fromDate: fromDate,
        toDate: toDate,
        reason: reason,
        status: LeaveStatus.pending,
      ),
    );
  }

  /// Sample only: removes the request, like the web "Cancel Request".
  @override
  Future<void> cancelLeave(int id) async {
    await Future.delayed(_latency);
    _requests.removeWhere((r) => r.id == id);
  }
}
