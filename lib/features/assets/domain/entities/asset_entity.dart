enum AssetStatus {
  active,
  inRepair,
  maintenance,
  retired;

  /// Value the API uses (`status=active` filter).
  String get apiValue => switch (this) {
    AssetStatus.active => 'active',
    AssetStatus.inRepair => 'in_repair',
    AssetStatus.maintenance => 'maintenance',
    AssetStatus.retired => 'retired',
  };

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

  /// When the asset was given to its current owner.
  final DateTime? assignedAt;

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
    this.assignedAt,
  });

  /// The warranty ended before [today].
  bool isWarrantyExpired(DateTime today) {
    final until = warrantyUntil;
    return until != null && until.isBefore(DateTime(today.year, today.month, today.day));
  }

  /// Needs attention: in repair / maintenance, or warranty expired.
  bool needsCare(DateTime today) =>
      status == AssetStatus.inRepair ||
      status == AssetStatus.maintenance ||
      isWarrantyExpired(today);
}
