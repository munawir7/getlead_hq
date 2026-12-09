import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';

/// `GET /api/leaves/my`:
///
/// ```json
/// {"ok": true, "year": 2025,
///  "balances": [{"leave_type": "Annual Leave", "total": 12, "used": 0, "remaining": 12}],
///  "leaves": [{"id": 156, "leave_type": "Casual Leave", "from_date": "2026-12-02",
///              "to_date": "2026-12-05", "days": 4, "reason": "family function",
///              "status": "pending", "approved_at": null, "applied_at": "2026-12-01 09:48"}],
///  "total": 1}
/// ```
///
/// The leave type has no separate key: its name ("Casual Leave") is used
/// both as the key sent back to the API and as the label.
class MyLeavesModel {
  final List<LeaveBalanceEntity> balances;

  /// Newest first.
  final List<LeaveRequestEntity> requests;

  const MyLeavesModel({required this.balances, required this.requests});

  factory MyLeavesModel.fromJson(Map<String, dynamic> json) {
    final requests = [
      for (final row in _rows(json['leaves']))
        if (leaveFromJson(row) case final leave?) leave,
    ]..sort((a, b) => b.fromDate.compareTo(a.fromDate));

    return MyLeavesModel(
      balances: [
        for (final row in _rows(json['balances']))
          if ((row['leave_type']?.toString().trim() ?? '').isNotEmpty)
            LeaveBalanceEntity(
              type: row['leave_type'].toString().trim(),
              label: row['leave_type'].toString().trim(),
              used: _int(row['used']),
              total: _int(row['total']),
            ),
      ],
      requests: requests,
    );
  }

  /// One leave row (also the `leave` in the apply reply); null if its dates
  /// cannot be read.
  static LeaveRequestEntity? leaveFromJson(Map<String, dynamic> row) {
    final from = _date(row['from_date']);
    final to = _date(row['to_date']);
    if (from == null || to == null) return null;
    final type = row['leave_type']?.toString().trim() ?? '';
    return LeaveRequestEntity(
      id: _int(row['id']),
      leaveType: type,
      leaveLabel: type,
      fromDate: from,
      toDate: to,
      reason: row['reason']?.toString().trim() ?? '',
      status: switch (row['status']?.toString().toLowerCase()) {
        'approved' => LeaveStatus.approved,
        'rejected' || 'declined' => LeaveStatus.rejected,
        _ => LeaveStatus.pending,
      },
    );
  }

  static Iterable<Map<String, dynamic>> _rows(Object? list) =>
      list is List ? list.whereType<Map<String, dynamic>>() : const [];

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  static DateTime? _date(Object? value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
