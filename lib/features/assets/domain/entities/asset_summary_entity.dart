import 'asset_entity.dart';

/// Numbers and chart data for the Asset Management dashboard.
class AssetSummaryEntity {
  final int totalAssets;
  final int activeAssets;

  /// Total purchase value of active assets, in rupees.
  final double activeValue;
  final int inRepair;
  final double repairCost;
  final int expiredWarranties;

  /// Asset count per type, biggest first (the web shows the top 8).
  final List<MapEntry<String, int>> byType;
  final Map<AssetStatus, int> byStatus;

  const AssetSummaryEntity({
    required this.totalAssets,
    required this.activeAssets,
    required this.activeValue,
    required this.inRepair,
    required this.repairCost,
    required this.expiredWarranties,
    required this.byType,
    required this.byStatus,
  });
}
