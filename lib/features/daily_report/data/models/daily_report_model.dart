import 'dart:convert';

import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';

class DailyReportModel extends DailyReportEntity {
  const DailyReportModel({
    required super.id,
    required super.date,
    required super.name,
    required super.role,
    required super.data,
    required super.time,
  });

  /// The report date comes from the row (`date` / `report_date`, or
  /// the day of `submitted_at`); [date] is used when the row has none
  /// (for example when one date was asked for).
  factory DailyReportModel.fromJson(Map<String, dynamic> json, {String? date}) {
    return DailyReportModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: _dateOf(json) ?? date ?? '',
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      data: _decodeReportData(json['report_data']),
      // `/reports/my` has no "time", only `submitted_at`
      // ("2026-12-02 09:46:54"), which the screen shows as "09:46 AM".
      time: _firstText(json['time']) ?? _firstText(json['submitted_at']) ?? '',
    );
  }

  static final RegExp _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}');

  static String? _firstText(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// "YYYY-MM-DD" from the row, if it has one.
  static String? _dateOf(Map<String, dynamic> json) {
    for (final key in const ['date', 'report_date', 'submitted_at']) {
      final value = json[key]?.toString().trim() ?? '';
      if (_isoDate.hasMatch(value)) return value.substring(0, 10);
    }
    return null;
  }

  /// `report_data` arrives as a JSON string inside the JSON (sometimes it
  /// may already be an object), so it is decoded a second time here.
  static Map<String, dynamic> _decodeReportData(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {
        // Broken report_data: show the report with empty fields.
      }
    }
    return {};
  }
}
