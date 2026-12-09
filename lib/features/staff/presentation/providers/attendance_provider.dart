import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';

class AttendanceProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetTodayAttendanceUseCase _getToday;
  final GetAttendanceMonthUseCase _getMonth;
  final CheckInUseCase _checkIn;
  final CheckOutUseCase _checkOut;

  AttendanceProvider(this._getToday, this._getMonth, this._checkIn, this._checkOut);

  TodayAttendanceEntity? _today;
  AttendanceMonth? _month;
  DateTime _selectedMonth = _currentMonth();

  bool _isLoading = false;
  String? _error;
  bool _isLoadingMonth = false;
  String? _monthError;
  bool _isMarking = false;
  String? _actionError;

  // Attendance History has its own month/year, like the web
  // (independent of the calendar arrows).
  /// Year range of the History dropdown (2023 – 2027).
  static const int firstYear = 2023;
  static const int lastYear = 2027;
  DateTime _historyMonth = _currentMonth();
  List<AttendanceRecordEntity> _historyRecords = [];
  bool _isLoadingHistory = false;
  String? _historyError;

  DateTime get historyMonth => _historyMonth;
  List<AttendanceRecordEntity> get historyRecords => _historyRecords;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyError => _historyError;

  /// Years in the history dropdown: 2023, 2024, … 2027. The current year is
  /// always included, so the list stays valid after 2027.
  List<int> get historyYears {
    final last = math.max(lastYear, DateTime.now().year);
    return [for (var y = firstYear; y <= last; y++) y];
  }

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  TodayAttendanceEntity? get today => _today;
  DateTime get selectedMonth => _selectedMonth;
  List<AttendanceRecordEntity> get records => _month?.records ?? const [];
  AttendanceSummaryEntity? get summary => _month?.summary;

  bool get hasLoaded => _today != null && _month != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoadingMonth => _isLoadingMonth;
  String? get monthError => _monthError;
  bool get isMarking => _isMarking;
  String? get actionError => _actionError;

  /// No browsing into future months.
  bool get canGoNext => _selectedMonth.isBefore(_currentMonth());

  /// Status for each day of the selected month, for the calendar.
  Map<int, AttendanceStatus> get statusByDay => {for (final r in records) r.date.day: r.status};

  /// Loads today and the selected month together.
  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final sameMonth = _historyMonth == _selectedMonth;
      final results = await Future.wait([
        _getToday(),
        _getMonth(year: _selectedMonth.year, month: _selectedMonth.month),
        if (!sameMonth) _getMonth(year: _historyMonth.year, month: _historyMonth.month),
      ]);
      _today = results[0] as TodayAttendanceEntity;
      _month = results[1] as AttendanceMonth;
      _historyRecords = (results[sameMonth ? 1 : 2] as AttendanceMonth).records;
      _error = null;
      _monthError = null;
      _historyError = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// History dropdowns. Any month can be chosen (a future month simply has
  /// no records, like the web).
  Future<void> setHistoryMonth(int month) => _loadHistory(DateTime(_historyMonth.year, month));

  Future<void> setHistoryYear(int year) => _loadHistory(DateTime(year, _historyMonth.month));

  Future<void> _loadHistory(DateTime target) async {
    if (target == _historyMonth) return;

    _historyMonth = target;
    _isLoadingHistory = true;
    _historyError = null;
    notifyListeners();

    try {
      final month = await _getMonth(year: target.year, month: target.month);
      if (_historyMonth != target) return; // user already picked another month
      _historyRecords = month.records;
    } catch (e) {
      if (_historyMonth == target) _historyError = AppException.messageOf(e);
    } finally {
      if (_historyMonth == target) {
        _isLoadingHistory = false;
        notifyListeners();
      }
    }
  }

  /// [delta] -1 for previous month, +1 for next month.
  Future<void> changeMonth(int delta) async {
    final target = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    if (target.isAfter(_currentMonth())) return;

    _selectedMonth = target;
    _isLoadingMonth = true;
    _monthError = null;
    notifyListeners();

    try {
      final month = await _getMonth(year: target.year, month: target.month);
      // Ignore late answers when the user has already moved to another month.
      if (_selectedMonth != target) return;
      _month = month;
    } catch (e) {
      if (_selectedMonth == target) _monthError = AppException.messageOf(e);
    } finally {
      if (_selectedMonth == target) {
        _isLoadingMonth = false;
        notifyListeners();
      }
    }
  }

  Future<bool> checkIn() => _mark(() => _checkIn(_today), checkingIn: true);

  Future<bool> checkOut() => _mark(() => _checkOut(_today), checkingIn: false);

  Future<bool> _mark(
    Future<TodayAttendanceEntity> Function() action, {
    required bool checkingIn,
  }) async {
    if (_isMarking) return false;

    _isMarking = true;
    _actionError = null;
    notifyListeners();

    try {
      _today = await action();
      await _refreshCurrentMonthQuietly();
      return true;
    } on AttendanceMarkedNotReloaded {
      // The server accepted it; show the time it was marked for now.
      final now = DateTime.now();
      final before = _today;
      _today = TodayAttendanceEntity(
        date: DateTime(now.year, now.month, now.day),
        checkIn: checkingIn ? now : before?.checkIn,
        checkOut: checkingIn ? before?.checkOut : now,
        status: before?.status,
      );
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;
    } finally {
      _isMarking = false;
      notifyListeners();
    }
  }

  /// Updates today's row, hours and counts after check in / out.
  /// A failure here must not turn a successful check in into an error.
  Future<void> _refreshCurrentMonthQuietly() async {
    final current = _currentMonth();
    final calendarIsCurrent = _selectedMonth == current;
    final historyIsCurrent = _historyMonth == current;
    if (!calendarIsCurrent && !historyIsCurrent) return;
    try {
      final month = await _getMonth(year: current.year, month: current.month);
      if (calendarIsCurrent && _selectedMonth == current) _month = month;
      if (historyIsCurrent && _historyMonth == current) _historyRecords = month.records;
    } catch (_) {
      // Keep the old data; the next refresh will catch up.
    }
  }
}
