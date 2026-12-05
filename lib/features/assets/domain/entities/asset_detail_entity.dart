import 'asset_entity.dart';

/// The asset details page (`GET /api/assets/{id}`). Repair, checkup and
/// assignment history are not shown on mobile.
class AssetDetailEntity {
  final AssetEntity asset;

  const AssetDetailEntity({required this.asset});
}
