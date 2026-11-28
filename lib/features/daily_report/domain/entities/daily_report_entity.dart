class DailyReportEntity {
  final int id;

  /// Report date as YYYY-MM-DD.
  final String date;
  final String name;
  final String role;
  final String tasks;
  final String decisions;
  final String notes;

  /// Submit time exactly as the API sends it. Format it in the UI.
  final String time;

  const DailyReportEntity({
    required this.id,
    required this.date,
    required this.name,
    required this.role,
    required this.tasks,
    required this.decisions,
    required this.notes,
    required this.time,
  });

  DateTime get reportDate => DateTime.parse(date);
}
