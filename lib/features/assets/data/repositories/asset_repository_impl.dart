import 'package:getlead_hq/features/assets/data/datasources/asset_datasource.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';

class AssetRepositoryImpl implements AssetRepository {
  final AssetDatasource datasource;

  const AssetRepositoryImpl(this.datasource);

  @override
  Future<List<AssetEntity>> getMyAssets() => datasource.getMyAssets();

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) => datasource.getAssetDetail(id);
}
