import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// "3 Total · 3 Active · 1 Needs care" for a list of assets.
class AssetSummary {
  final int total;
  final int active;
  final int needsCare;

  const AssetSummary({required this.total, required this.active, required this.needsCare});

  /// Counts [assets] on [today] (warranty expiry depends on the day).
  factory AssetSummary.of(List<AssetEntity> assets, DateTime today) {
    return AssetSummary(
      total: assets.length,
      active: assets.where((a) => a.status == AssetStatus.active).length,
      needsCare: assets.where((a) => a.needsCare(today)).length,
    );
  }
}
