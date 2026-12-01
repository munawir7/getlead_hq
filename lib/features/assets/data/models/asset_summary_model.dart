import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_summary_entity.dart';

/// Dashboard numbers from `GET /assets/api/dashboard` (the web Assets page):
///
/// ```json
/// {"ok": true, "total": 144, "total_value": 523893.98, "repair_cost": 0,
///  "in_repair": 4, "expired_warranty": 8,
///  "by_type":   [{"type": "other", "cnt": 47}, ...],
///  "by_status": [{"status": "active", "cnt": 137}, ...]}
/// ```
///
/// The reply also has lists the app does not show yet (by_owner,
/// recent_assign, old_assets, ...); they are ignored.
class AssetSummaryModel extends AssetSummaryEntity {
  const AssetSummaryModel({
    required super.totalAssets,
    required super.activeAssets,
    required super.activeValue,
    required super.inRepair,
    required super.repairCost,
    required super.expiredWarranties,
    required super.byType,
    required super.byStatus,
  });

  factory AssetSummaryModel.fromJson(Map<String, dynamic> json) {
    // Type names come as the web stores them ("other", "Monitor"); shown as-is,
    // like the web chart. Biggest first.
    final byType = <MapEntry<String, int>>[
      for (final row in _rows(json['by_type']))
        if ((row['type']?.toString().trim() ?? '').isNotEmpty)
          MapEntry(row['type'].toString().trim(), _int(row['cnt'])),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final byStatus = <AssetStatus, int>{};
    for (final row in _rows(json['by_status'])) {
      final status = AssetStatus.fromApi(row['status']?.toString());
      byStatus[status] = (byStatus[status] ?? 0) + _int(row['cnt']);
    }

    return AssetSummaryModel(
      totalAssets: _int(json['total']),
      activeAssets: byStatus[AssetStatus.active] ?? 0,
      // The web card "Active Value" shows total_value (₹5.24L).
      activeValue: _double(json['total_value']),
      inRepair: _int(json['in_repair']),
      repairCost: _double(json['repair_cost']),
      expiredWarranties: _int(json['expired_warranty']),
      byType: byType,
      byStatus: byStatus,
    );
  }

  static Iterable<Map<String, dynamic>> _rows(Object? list) =>
      list is List ? list.whereType<Map<String, dynamic>>() : const [];

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
}
