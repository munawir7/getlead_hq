/// Monthly numbers shown in the four stat tiles.
class AttendanceSummaryEntity {
  final int workingDays;
  final int present;
  final int absent;
  final Duration totalWorked;

  const AttendanceSummaryEntity({
    required this.workingDays,
    required this.present,
    required this.absent,
    required this.totalWorked,
  });
}
