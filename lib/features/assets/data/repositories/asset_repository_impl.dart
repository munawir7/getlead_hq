import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/repositories/asset_repository.dart';
import '../datasources/asset_datasource.dart';

class AssetRepositoryImpl implements AssetRepository {
  final AssetDatasource datasource;

  const AssetRepositoryImpl(this.datasource);

  @override
  Future<List<AssetEntity>> getMyAssets() => datasource.getMyAssets();

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) => datasource.getAssetDetail(id);
}
