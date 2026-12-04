class DailyReportEntity {
  final int id;

  /// Report date as YYYY-MM-DD.
  final String date;
  final String name;
  final String role;

  /// The answers (`report_data`), keyed like the web's report questions:
  /// "tasks", "calls_made", "payments"... See ReportForms.
  final Map<String, dynamic> data;

  /// Submit time exactly as the API sends it. Format it in the UI.
  final String time;

  const DailyReportEntity({
    required this.id,
    required this.date,
    required this.name,
    required this.role,
    required this.data,
    required this.time,
  });

  DateTime get reportDate => DateTime.parse(date);
}
