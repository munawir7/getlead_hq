import 'dart:convert';

import '../../domain/entities/daily_report_entity.dart';

class DailyReportModel extends DailyReportEntity {
  const DailyReportModel({
    required super.id,
    required super.date,
    required super.name,
    required super.role,
    required super.tasks,
    required super.decisions,
    required super.notes,
    required super.time,
  });

  /// [date] is the date that was requested, because the summary rows do not
  /// carry their own date.
  factory DailyReportModel.fromJson(
    Map<String, dynamic> json, {
    required String date,
  }) {
    final data = _decodeReportData(json['report_data']);

    return DailyReportModel(
      id: json['id'] as int? ?? 0,
      date: date,
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      tasks: data['tasks']?.toString() ?? '',
      decisions: data['decisions']?.toString() ?? '',
      notes: data['notes']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
    );
  }

  /// `report_data` arrives as a JSON string inside the JSON (sometimes it
  /// may already be an object), so it is decoded a second time here.
  static Map<String, dynamic> _decodeReportData(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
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
