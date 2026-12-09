import 'package:getlead_hq/core/utils/time_helper.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';

/// One month from `GET /api/attendance/my?month=10&year=2026`:
///
/// ```json
/// {"ok": true, "month": 10, "year": 2026,
///  "summary": {"working_days": 22, "present": 23, "half_day": 1,
///              "on_leave": 0, "absent": 0, "late_days": 0, "total_hours": 0},
///  "records": [{"date": "2026-10-12", "day": "Mon", "status": "half_day",
///               "check_in": null, "check_out": null, "late_minutes": 0,
///               "hours": null, "remarks": "LATE ARRIVAL"}]}
/// ```
class AttendanceMonthModel {
  final AttendanceSummaryEntity summary;

  /// Newest first, like the API.
  final List<AttendanceRecordEntity> records;

  const AttendanceMonthModel({required this.summary, required this.records});

  factory AttendanceMonthModel.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rows = json['records'] is List ? json['records'] as List : const [];

    return AttendanceMonthModel(
      summary: AttendanceSummaryEntity(
        workingDays: _int(summary['working_days']),
        present: _int(summary['present']),
        absent: _int(summary['absent']),
        totalWorked: _hours(summary['total_hours']) ?? Duration.zero,
      ),
      records: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          if (DateTime.tryParse(row['date']?.toString() ?? '') != null) _record(row),
      ],
    );
  }

  static AttendanceRecordEntity _record(Map<String, dynamic> row) {
    final parsed = DateTime.parse(row['date'].toString());
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    final remarks = row['remarks']?.toString().trim() ?? '';
    return AttendanceRecordEntity(
      date: date,
      checkIn: _time(date, row['check_in']),
      checkOut: _time(date, row['check_out']),
      status: _status(row['status']?.toString()),
      remarks: remarks.isEmpty ? null : remarks,
    );
  }

  /// Today from a check in / check out success reply:
  ///
  /// ```json
  /// {"ok": true, "message": "Checked out successfully", "date": "2026-12-03",
  ///  "check_in": "09:35", "check_out": "16:49", "hours": 7.25}
  /// ```
  ///
  /// Null when the reply has no date or no check in time, so the caller
  /// reads today from `/attendance/my` instead.
  static TodayAttendanceEntity? todayFromMarkReply(Object? data) {
    if (data is! Map) return null;
    final parsed = DateTime.tryParse(data['date']?.toString().trim() ?? '');
    if (parsed == null) return null;
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    final checkIn = _time(date, data['check_in']);
    if (checkIn == null) return null;
    return TodayAttendanceEntity(
      date: date,
      checkIn: checkIn,
      checkOut: _time(date, data['check_out']),
      status: AttendanceStatus.present,
    );
  }

  static AttendanceStatus _status(String? value) => switch (value?.toLowerCase()) {
    'absent' => AttendanceStatus.absent,
    'half_day' || 'halfday' || 'half day' => AttendanceStatus.halfDay,
    'leave' || 'on_leave' => AttendanceStatus.leave,
    _ => AttendanceStatus.present,
  };

  /// Check in / out: always null so far. Accepts "09:30", "09:30:00" (on
  /// [date], server time = phone time in India) or a full date-time.
  static DateTime? _time(DateTime date, Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return null;
    final clock = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$').firstMatch(text);
    if (clock != null) {
      return DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(clock[1]!),
        int.parse(clock[2]!),
        int.parse(clock[3] ?? '0'),
      );
    }
    return parseApiDateTime(text);
  }

  /// `total_hours` as a number of hours (e.g. 7.5 -> 7h 30m).
  static Duration? _hours(Object? value) {
    final hours = value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');
    return hours == null ? null : Duration(minutes: (hours * 60).round());
  }

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
}
