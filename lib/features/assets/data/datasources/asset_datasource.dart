import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_query.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../../domain/entities/qr_label_entity.dart';

/// Source of asset data.
///
/// Today only [AssetSampleDatasource] implements this. When the Assets API
/// is known, add `AssetApiDatasource` (Dio + safeApiCall + models) and switch
/// it in main.dart.
abstract class AssetDatasource {
  Future<AssetSummaryEntity> getSummary();

  Future<List<AssetEntity>> getMyAssets();

  Future<AssetPage> getAssets({required AssetFilter filter, required int page, required int pageSize});

  Future<AssetFilterOptions> getFilterOptions();

  Future<AssetDetailEntity> getAssetDetail(int id);

  Future<List<QrLabelEntity>> getQrLabels();

  Future<AssetEntity?> findAssetByQr(String code);

  Future<void> mapQr({required String code, required int assetId});
}
