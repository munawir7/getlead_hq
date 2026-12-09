import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// Assets for the logged-in staff member. The mobile app is for staff only:
/// company-wide asset lists and numbers stay on the web.
abstract class AssetRepository {
  /// Assets assigned to the logged-in staff member.
  Future<List<AssetEntity>> getMyAssets();

  Future<AssetDetailEntity> getAssetDetail(int id);
}
