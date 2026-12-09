import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// Source of asset data: AssetApiDatasource (live) or AssetSampleDatasource
/// (tests).
abstract class AssetDatasource {
  Future<List<AssetEntity>> getMyAssets();

  Future<AssetDetailEntity> getAssetDetail(int id);
}
