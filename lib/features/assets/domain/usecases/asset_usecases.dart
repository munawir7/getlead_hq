import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';

/// The assets assigned to me (Assets tab).
class GetMyAssetsUseCase {
  final AssetRepository repository;

  const GetMyAssetsUseCase(this.repository);

  Future<List<AssetEntity>> call() => repository.getMyAssets();
}

/// One of my assets in full (details page).
class GetAssetDetailUseCase {
  final AssetRepository repository;

  const GetAssetDetailUseCase(this.repository);

  Future<AssetDetailEntity> call(int id) => repository.getAssetDetail(id);
}
