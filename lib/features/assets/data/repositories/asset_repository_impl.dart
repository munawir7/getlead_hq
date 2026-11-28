import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_query.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../../domain/entities/qr_label_entity.dart';
import '../../domain/repositories/asset_repository.dart';
import '../datasources/asset_datasource.dart';

class AssetRepositoryImpl implements AssetRepository {
  final AssetDatasource datasource;

  const AssetRepositoryImpl(this.datasource);

  @override
  Future<AssetSummaryEntity> getSummary() => datasource.getSummary();

  @override
  Future<List<AssetEntity>> getMyAssets() => datasource.getMyAssets();

  @override
  Future<AssetPage> getAssets({
    required AssetFilter filter,
    required int page,
    required int pageSize,
  }) =>
      datasource.getAssets(filter: filter, page: page, pageSize: pageSize);

  @override
  Future<AssetFilterOptions> getFilterOptions() => datasource.getFilterOptions();

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) => datasource.getAssetDetail(id);

  @override
  Future<List<QrLabelEntity>> getQrLabels() => datasource.getQrLabels();

  @override
  Future<AssetEntity?> findAssetByQr(String code) => datasource.findAssetByQr(code);

  @override
  Future<void> mapQr({required String code, required int assetId}) =>
      datasource.mapQr(code: code, assetId: assetId);
}
