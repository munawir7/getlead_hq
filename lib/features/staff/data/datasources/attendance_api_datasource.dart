import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/features/staff/data/datasources/attendance_datasource.dart';
import 'package:getlead_hq/features/staff/data/models/attendance_month_model.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';

/// Attendance from the live API: `GET /api/attendance/my?month=&year=`.
///
/// One request per month gives the records, the summary and today's row.
/// A loaded past month is reused (the history list, the summary tiles and
/// the yearly chart ask for the same months); the current month is always
/// asked again because it changes during the day.
///
/// Check in / check out: `POST /api/attendance/check-in` and `/check-out`.
class AttendanceApiDatasource implements AttendanceDatasource {
  final Dio dio;
  final DateTime Function() _now;

  final Map<String, Future<AttendanceMonthModel>> _months = {};

  AttendanceApiDatasource(this.dio, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  Future<AttendanceMonthModel> _month(int year, int month) {
    final key = '$year-$month';
    final cached = _months[key];
    if (cached != null) return cached;

    final request = safeApiCall(() async {
      final response = await dio.get(
        ApiConstants.myAttendance,
        queryParameters: {'month': month, 'year': year},
      );
      return AttendanceMonthModel.fromJson(response.data as Map<String, dynamic>);
    });
    _months[key] = request;
    // A failed month is not kept, so Retry asks the server again.
    request.catchError((Object _) {
      _months.remove(key);
      return const AttendanceMonthModel(
        summary: AttendanceSummaryEntity(
          workingDays: 0,
          present: 0,
          absent: 0,
          totalWorked: Duration.zero,
        ),
        records: [],
      );
    });
    return request;
  }

  @override
  Future<List<AttendanceRecordEntity>> getMonthRecords({
    required int year,
    required int month,
  }) async {
    // The current month changes during the day, so always ask again.
    if (_isCurrentMonth(year, month)) _months.remove('$year-$month');
    return (await _month(year, month)).records;
  }

  @override
  Future<AttendanceSummaryEntity> getMonthSummary({required int year, required int month}) async =>
      (await _month(year, month)).summary;

  /// Today's row from this month's records (check in / out are null until
  /// the attendance system sends times).
  @override
  Future<TodayAttendanceEntity> getToday() async {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final records = (await _month(today.year, today.month)).records;
    final row = records.where((r) => r.date == today).firstOrNull;
    return TodayAttendanceEntity(
      date: today,
      checkIn: row?.checkIn,
      checkOut: row?.checkOut,
      status: row?.status,
    );
  }

  /// Present days per month for the dashboard chart: one request per past
  /// month of [year] (in parallel); future months are 0.
  @override
  Future<List<int>> getYearlyPresentDays(int year) async {
    final now = _now();
    final lastMonth = year < now.year ? 12 : (year == now.year ? now.month : 0);
    final counts = await Future.wait([
      for (var month = 1; month <= 12; month++)
        month <= lastMonth ? _month(year, month).then((m) => m.summary.present) : Future.value(0),
    ]);
    return counts;
  }

  /// `POST /api/attendance/check-in`. A refusal comes back as
  /// `{"ok": false, "error": "Attendance already marked as present for today"}`
  /// and is shown as it is.
  @override
  Future<TodayAttendanceEntity> checkIn() => _markAndReload(ApiConstants.checkIn);

  /// `POST /api/attendance/check-out`. Success:
  /// `{"ok": true, "date": "2026-12-03", "check_in": "09:35", "check_out": "16:49", "hours": 7.25}`.
  /// Refusal example: `{"ok": false, "error": "You have not checked in today"}`.
  @override
  Future<TodayAttendanceEntity> checkOut() => _markAndReload(ApiConstants.checkOut);

  /// Today's times come from the success reply itself; only when the reply
  /// has no usable date / check in time is today read again from
  /// `/attendance/my`.
  Future<TodayAttendanceEntity> _markAndReload(String path) async {
    // A refusal here ("already marked"...) is a real failure.
    final response = await safeApiCall(() => dio.post(path));
    final now = _now();
    // The month list (history, summary) must show the new times next time.
    _months.remove('${now.year}-${now.month}');

    final fromReply = AttendanceMonthModel.todayFromMarkReply(response.data);
    if (fromReply != null) return fromReply;

    try {
      return await getToday();
    } catch (_) {
      // Marked, only the reload failed: not an error for the user.
      throw const AttendanceMarkedNotReloaded();
    }
  }

  bool _isCurrentMonth(int year, int month) {
    final now = _now();
    return now.year == year && now.month == month;
  }
}
