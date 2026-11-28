import '../entities/asset_entity.dart';
import '../entities/asset_query.dart';
import '../entities/asset_summary_entity.dart';
import '../repositories/asset_repository.dart';

class AssetDashboard {
  final AssetSummaryEntity summary;
  final List<AssetEntity> myAssets;

  const AssetDashboard({required this.summary, required this.myAssets});
}

/// Summary and "My Assets" together (in parallel).
class GetAssetDashboardUseCase {
  final AssetRepository repository;

  const GetAssetDashboardUseCase(this.repository);

  Future<AssetDashboard> call() async {
    final results = await Future.wait([repository.getSummary(), repository.getMyAssets()]);
    return AssetDashboard(
      summary: results[0] as AssetSummaryEntity,
      myAssets: results[1] as List<AssetEntity>,
    );
  }
}

class GetAssetsUseCase {
  static const int pageSize = 25;

  final AssetRepository repository;

  const GetAssetsUseCase(this.repository);

  Future<AssetPage> call({required AssetFilter filter, int page = 1}) =>
      repository.getAssets(filter: filter, page: page, pageSize: pageSize);
}

class GetAssetFilterOptionsUseCase {
  final AssetRepository repository;

  const GetAssetFilterOptionsUseCase(this.repository);

  Future<AssetFilterOptions> call() => repository.getFilterOptions();
}
