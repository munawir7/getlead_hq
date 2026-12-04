import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/attendance_summary_entity.dart';
import '../../domain/entities/leave_request_entity.dart';
import '../../domain/usecases/attendance_usecases.dart';
import '../../domain/usecases/dashboard_usecases.dart';
import '../../domain/usecases/get_leave_overview_usecase.dart';

/// Staff Section dashboard: four number cards and three charts.
/// Each chart has its own month/year selector and loading state, so
/// changing one chart never blanks the rest of the page.
class StaffDashboardProvider extends ChangeNotifier with SafeChangeNotifier {
  /// Data starts in 2025, but the chart year dropdowns always offer at
  /// least [minYearsShown] years (this year and the 4 before it).
  static const int firstYear = 2025;
  static const int minYearsShown = 5;

  final GetAttendanceMonthUseCase _getMonth;
  final GetLeaveOverviewUseCase _getLeaveOverview;
  final GetYearlyAttendanceUseCase _getYearlyAttendance;
  final GetYearlyLeaveUseCase _getYearlyLeave;

  StaffDashboardProvider(
    this._getMonth,
    this._getLeaveOverview,
    this._getYearlyAttendance,
    this._getYearlyLeave,
  );

  // Number cards
  AttendanceSummaryEntity? _summary;
  int _leaveUsed = 0;
  int _leaveTotal = 0;
  int _pendingRequests = 0;

  // Working hours chart
  DateTime _hoursMonth = _currentMonth();
  Map<int, double> _dailyHours = {};
  bool _isLoadingHours = false;

  // Attendance chart
  int _attendanceYear = DateTime.now().year;
  List<int> _monthlyPresent = List.filled(12, 0);
  bool _isLoadingAttendanceYear = false;

  // Leave chart
  int _leaveYear = DateTime.now().year;
  List<int> _monthlyLeave = List.filled(12, 0);
  bool _isLoadingLeaveYear = false;

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  AttendanceSummaryEntity? get summary => _summary;
  int get leaveUsed => _leaveUsed;
  int get leaveTotal => _leaveTotal;
  int get pendingRequests => _pendingRequests;

  DateTime get hoursMonth => _hoursMonth;
  Map<int, double> get dailyHours => _dailyHours;
  bool get isLoadingHours => _isLoadingHours;
  bool get canGoNextHoursMonth => _hoursMonth.isBefore(_currentMonth());

  int get attendanceYear => _attendanceYear;
  List<int> get monthlyPresent => _monthlyPresent;
  bool get isLoadingAttendanceYear => _isLoadingAttendanceYear;

  int get leaveYear => _leaveYear;
  List<int> get monthlyLeave => _monthlyLeave;
  bool get isLoadingLeaveYear => _isLoadingLeaveYear;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  /// Newest first: this year back to [firstYear], and never fewer than
  /// [minYearsShown] years (2026 → 2026, 2025, 2024, 2023, 2022).
  List<int> get availableYears {
    final thisYear = DateTime.now().year;
    final oldest = math.min(firstYear, thisYear - (minYearsShown - 1));
    return [for (var y = thisYear; y >= oldest; y--) y];
  }

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final current = _currentMonth();
      final results = await Future.wait([
        _getMonth(year: current.year, month: current.month),
        _getLeaveOverview(),
        _getYearlyAttendance(_attendanceYear),
        _getYearlyLeave(_leaveYear),
        if (_hoursMonth != current) _getMonth(year: _hoursMonth.year, month: _hoursMonth.month),
      ]);

      final month = results[0] as AttendanceMonth;
      final leave = results[1] as LeaveOverview;
      _summary = month.summary;
      _leaveUsed = leave.balances.fold(0, (sum, b) => sum + b.used);
      _leaveTotal = leave.balances.fold(0, (sum, b) => sum + b.total);
      _pendingRequests = leave.requests.where((r) => r.status == LeaveStatus.pending).length;
      _monthlyPresent = results[2] as List<int>;
      _monthlyLeave = results[3] as List<int>;
      _dailyHours = _hoursByDay(results.length > 4 ? results[4] as AttendanceMonth : month);

      _hasLoaded = true;
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeHoursMonth(int delta) async {
    final target = DateTime(_hoursMonth.year, _hoursMonth.month + delta);
    if (target.isAfter(_currentMonth())) return;

    _hoursMonth = target;
    _isLoadingHours = true;
    notifyListeners();

    try {
      final month = await _getMonth(year: target.year, month: target.month);
      if (_hoursMonth == target) _dailyHours = _hoursByDay(month);
    } catch (_) {
      if (_hoursMonth == target) _dailyHours = {};
    } finally {
      if (_hoursMonth == target) {
        _isLoadingHours = false;
        notifyListeners();
      }
    }
  }

  Future<void> setAttendanceYear(int year) async {
    if (year == _attendanceYear) return;
    _attendanceYear = year;
    _isLoadingAttendanceYear = true;
    notifyListeners();

    try {
      final values = await _getYearlyAttendance(year);
      if (_attendanceYear == year) _monthlyPresent = values;
    } catch (_) {
      if (_attendanceYear == year) _monthlyPresent = List.filled(12, 0);
    } finally {
      if (_attendanceYear == year) {
        _isLoadingAttendanceYear = false;
        notifyListeners();
      }
    }
  }

  Future<void> setLeaveYear(int year) async {
    if (year == _leaveYear) return;
    _leaveYear = year;
    _isLoadingLeaveYear = true;
    notifyListeners();

    try {
      final values = await _getYearlyLeave(year);
      if (_leaveYear == year) _monthlyLeave = values;
    } catch (_) {
      if (_leaveYear == year) _monthlyLeave = List.filled(12, 0);
    } finally {
      if (_leaveYear == year) {
        _isLoadingLeaveYear = false;
        notifyListeners();
      }
    }
  }

  static Map<int, double> _hoursByDay(AttendanceMonth month) => {
        for (final r in month.records)
          if (r.worked != null) r.date.day: r.worked!.inMinutes / 60,
      };
}
