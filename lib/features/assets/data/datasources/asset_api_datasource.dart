import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_datasource.dart';
import 'package:getlead_hq/features/assets/data/models/asset_detail_model.dart';
import 'package:getlead_hq/features/assets/data/models/asset_model.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// Assets from the live API:
/// - `GET /api/assets/my` (my assets)
/// - `GET /api/assets/{id}` (details of one of them)
class AssetApiDatasource implements AssetDatasource {
  final Dio dio;
  final TokenStorage tokenStorage;

  AssetApiDatasource(this.dio, this.tokenStorage);

  @override
  Future<List<AssetEntity>> getMyAssets() {
    return safeApiCall(() async {
      final response = await dio.get(ApiConstants.myAssets);
      // Every asset in this reply is mine, so the owner is the logged-in user.
      final me = await tokenStorage.readStaffName();
      return AssetModel.listFromMyAssets(response.data, ownerName: me);
    });
  }

  /// `GET /api/assets/{id}` -> `{"ok": true, "asset": {...}}`.
  @override
  Future<AssetDetailEntity> getAssetDetail(int id) {
    return safeApiCall(() async {
      final response = await dio.get(ApiConstants.assetDetail(id));
      return AssetDetailModel.fromJson(response.data as Map<String, dynamic>);
    });
  }
}
