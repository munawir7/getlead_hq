enum AssetStatus {
  active,
  inRepair,
  maintenance,
  retired;

  static AssetStatus fromApi(String? value) => switch (value) {
        'in_repair' || 'repair' => AssetStatus.inRepair,
        'maintenance' => AssetStatus.maintenance,
        'retired' || 'disposed' => AssetStatus.retired,
        _ => AssetStatus.active,
      };
}

class AssetEntity {
  final int id;

  /// Asset tag, for example AST-097.
  final String tag;
  final String name;

  /// Category such as laptop, mobile, printer, networking.
  final String type;
  final String? brand;
  final String? serialNumber;
  final String? ownerName;
  final DateTime? purchaseDate;
  final double? purchaseValue;
  final DateTime? warrantyUntil;
  final AssetStatus status;
  final String? remarks;
  final DateTime? lastCheckup;
  final String? model;
  final String? vendor;
  final String? notes;
  final DateTime? nextCheckup;
  final int? checkupEveryDays;

  /// QR label mapped to this asset, for example GL-0007.
  final String? qrCode;

  const AssetEntity({
    required this.id,
    required this.tag,
    required this.name,
    required this.type,
    required this.status,
    this.brand,
    this.serialNumber,
    this.ownerName,
    this.purchaseDate,
    this.purchaseValue,
    this.warrantyUntil,
    this.remarks,
    this.lastCheckup,
    this.model,
    this.vendor,
    this.notes,
    this.nextCheckup,
    this.checkupEveryDays,
    this.qrCode,
  });

  AssetEntity withQrCode(String? code) => AssetEntity(
        id: id,
        tag: tag,
        name: name,
        type: type,
        status: status,
        brand: brand,
        serialNumber: serialNumber,
        ownerName: ownerName,
        purchaseDate: purchaseDate,
        purchaseValue: purchaseValue,
        warrantyUntil: warrantyUntil,
        remarks: remarks,
        lastCheckup: lastCheckup,
        model: model,
        vendor: vendor,
        notes: notes,
        nextCheckup: nextCheckup,
        checkupEveryDays: checkupEveryDays,
        qrCode: code,
      );

  bool isWarrantyExpired(DateTime today) {
    final until = warrantyUntil;
    return until != null && until.isBefore(DateTime(today.year, today.month, today.day));
  }
}
