import '../entities/asset_detail_entity.dart';
import '../entities/asset_entity.dart';
import '../entities/asset_query.dart';
import '../entities/asset_summary_entity.dart';
import '../entities/qr_label_entity.dart';

abstract class AssetRepository {
  Future<AssetSummaryEntity> getSummary();

  /// Assets assigned to the logged-in staff member.
  Future<List<AssetEntity>> getMyAssets();

  /// [page] starts at 1.
  Future<AssetPage> getAssets({required AssetFilter filter, required int page, required int pageSize});

  Future<AssetFilterOptions> getFilterOptions();

  Future<AssetDetailEntity> getAssetDetail(int id);

  /// All printed labels with their mapping (GL-0001 … GL-0200).
  Future<List<QrLabelEntity>> getQrLabels();

  /// The asset mapped to [code], or null when the label is not mapped.
  Future<AssetEntity?> findAssetByQr(String code);

  Future<void> mapQr({required String code, required int assetId});
}
