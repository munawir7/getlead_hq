import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_exception.dart';
import '../entities/asset_detail_entity.dart';
import '../entities/asset_entity.dart';
import '../entities/qr_label_entity.dart';
import '../repositories/asset_repository.dart';

class GetAssetDetailUseCase {
  final AssetRepository repository;

  const GetAssetDetailUseCase(this.repository);

  Future<AssetDetailEntity> call(int id) => repository.getAssetDetail(id);
}

class GetQrLabelsUseCase {
  final AssetRepository repository;

  const GetQrLabelsUseCase(this.repository);

  Future<List<QrLabelEntity>> call() => repository.getQrLabels();
}

/// Scan result -> asset. Rejects anything that is not a Getlead label.
class FindAssetByQrUseCase {
  final AssetRepository repository;

  const FindAssetByQrUseCase(this.repository);

  /// Returns the label code and the mapped asset (null when not mapped).
  Future<({String code, AssetEntity? asset})> call(String rawScan) async {
    final code = QrCodeParser.parse(rawScan);
    if (code == null) throw const AppException(AppStrings.notAGetleadLabel);
    return (code: code, asset: await repository.findAssetByQr(code));
  }
}

/// Rules for linking a label to an asset:
/// - the scan must be a Getlead label
/// - the label must exist
/// - a label belongs to one asset only
/// - an asset has one label only
class MapQrUseCase {
  final AssetRepository repository;

  const MapQrUseCase(this.repository);

  /// Returns the mapped label code.
  Future<String> call({required String rawScan, required AssetEntity asset}) async {
    final code = QrCodeParser.parse(rawScan);
    if (code == null) throw const AppException(AppStrings.notAGetleadLabel);

    final current = asset.qrCode;
    if (current != null && current != code) {
      throw AppException(AppStrings.assetAlreadyHasQr(current));
    }

    final labels = await repository.getQrLabels();
    QrLabelEntity? label;
    for (final l in labels) {
      if (l.code == code) label = l;
    }
    if (label == null) throw AppException(AppStrings.unknownLabel(code));
    if (label.isMapped && label.assetId != asset.id) {
      throw AppException(AppStrings.labelAlreadyMapped(code, label.assetTag ?? ''));
    }
    if (label.assetId == asset.id) return code; // already linked, nothing to do

    await repository.mapQr(code: code, assetId: asset.id);
    return code;
  }
}
