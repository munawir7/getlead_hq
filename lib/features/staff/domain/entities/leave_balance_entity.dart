/// How much of one leave type is used this year.
class LeaveBalanceEntity {
  /// Key sent to the API, for example `annual`.
  final String type;

  /// Name shown to the user, for example `Annual Leave`.
  final String label;
  final int used;
  final int total;

  const LeaveBalanceEntity({
    required this.type,
    required this.label,
    required this.used,
    required this.total,
  });

  int get remaining => (total - used).clamp(0, total);

  /// 0.0 – 1.0, for progress bars.
  double get usedRatio => total == 0 ? 0 : (used / total).clamp(0, 1);
}

/// Totals over all leave types.
extension LeaveBalancesTotals on List<LeaveBalanceEntity> {
  /// Days used, all types together.
  int get totalUsed => fold(0, (sum, b) => sum + b.used);

  /// Days allowed, all types together.
  int get totalAllowance => fold(0, (sum, b) => sum + b.total);
}
