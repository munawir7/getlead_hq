import '../../../../core/error/app_exception.dart';
import '../entities/asset_detail_entity.dart';
import '../entities/asset_entity.dart';
import '../entities/asset_query.dart';
import '../entities/asset_summary_entity.dart';
import '../repositories/asset_repository.dart';

class AssetDashboard {
  /// null when the dashboard numbers could not be loaded ([summaryError]).
  final AssetSummaryEntity? summary;
  final String? summaryError;
  final List<AssetEntity> myAssets;

  const AssetDashboard({required this.summary, required this.myAssets, this.summaryError});
}

/// Summary and "My Assets" together (in parallel).
///
/// They come from different endpoints, so one failing must not hide the
/// other: a failed summary gives [AssetDashboard.summaryError] and My Assets
/// still shows. Only a failed My Assets fails the whole call.
class GetAssetDashboardUseCase {
  final AssetRepository repository;

  const GetAssetDashboardUseCase(this.repository);

  /// [withSummary] false (staff): only My Assets; the company-wide numbers
  /// are not even requested.
  Future<AssetDashboard> call({bool withSummary = true}) async {
    final summary = withSummary
        ? repository.getSummary().then<(AssetSummaryEntity?, String?)>(
            (s) => (s, null),
            onError: (Object e) => (null, AppException.messageOf(e)),
          )
        : Future.value(const (null, null));
    final myAssets = await repository.getMyAssets();
    final (data, error) = await summary;
    return AssetDashboard(summary: data, summaryError: error, myAssets: myAssets);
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

class GetAssetDetailUseCase {
  final AssetRepository repository;

  const GetAssetDetailUseCase(this.repository);

  Future<AssetDetailEntity> call(int id) => repository.getAssetDetail(id);
}
