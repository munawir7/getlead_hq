import 'package:getlead_hq/features/assets/data/models/asset_model.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';

/// `GET /api/assets/{id}` -> `{"ok": true, "asset": {...}}`.
///
/// The reply also has `repairs` and `checkups`; the mobile app does not show
/// them (staff see the full history on the web).
class AssetDetailModel extends AssetDetailEntity {
  const AssetDetailModel({required super.asset});

  factory AssetDetailModel.fromJson(Map<String, dynamic> body) {
    final json = body['asset'] is Map<String, dynamic>
        ? body['asset'] as Map<String, dynamic>
        : body;
    return AssetDetailModel(asset: AssetModel.fromDetailJson(json));
  }
}
