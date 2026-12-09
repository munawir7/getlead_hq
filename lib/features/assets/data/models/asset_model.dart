import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// One row of `GET /api/assets/my`:
///
/// ```json
/// {"ok": true, "total": 8, "assets": [{
///   "id": 17, "asset_tag": "GLA017", "name": "Lenovo monitor",
///   "type": "monitor", "brand": "Lenovo", "model": "90HX0006IN#M-ON",
///   "serial_number": "PG018…", "status": "active",
///   "assigned_at": "2026-02-20", "warranty_expiry": null,
///   "last_checkup": null, "next_checkup": null, "notes": "INV-N-5561"
/// }]}
/// ```
///
/// Empty strings ("model": "") are treated as "not set". The reply has no
/// owner field because every asset in it belongs to the logged-in user, so
/// the owner name is passed in.
class AssetModel extends AssetEntity {
  const AssetModel({
    required super.id,
    required super.tag,
    required super.name,
    required super.type,
    required super.status,
    super.brand,
    super.model,
    super.serialNumber,
    super.ownerName,
    super.warrantyUntil,
    super.lastCheckup,
    super.nextCheckup,
    super.notes,
    super.purchaseDate,
    super.remarks,
    super.checkupEveryDays,
    super.assignedAt,
  });

  /// The `asset` of `GET /api/assets/{id}`: the same fields as `/assets/my`
  /// plus `assigned_to` (the owner's name), `purchase_date`,
  /// `checkup_interval` (days) and `remarks`.
  factory AssetModel.fromDetailJson(Map<String, dynamic> json) {
    final base = AssetModel.fromMyAssetsJson(json, ownerName: _text(json['assigned_to']));
    return AssetModel(
      id: base.id,
      tag: base.tag,
      name: base.name,
      type: base.type,
      status: base.status,
      brand: base.brand,
      model: base.model,
      serialNumber: base.serialNumber,
      ownerName: base.ownerName,
      warrantyUntil: base.warrantyUntil,
      lastCheckup: base.lastCheckup,
      nextCheckup: base.nextCheckup,
      notes: base.notes,
      assignedAt: base.assignedAt,
      purchaseDate: _date(json['purchase_date']),
      remarks: _text(json['remarks']),
      checkupEveryDays: (json['checkup_interval'] as num?)?.toInt(),
    );
  }

  factory AssetModel.fromMyAssetsJson(Map<String, dynamic> json, {String? ownerName}) {
    return AssetModel(
      id: jsonInt(json['id']) ?? (throw const FormatException('Asset without id')),
      tag: _text(json['asset_tag']) ?? '',
      name: _text(json['name']) ?? '',
      // The web uses mixed case ("Mouse", "other", "Other"); one style here.
      type: (_text(json['type']) ?? 'other').toLowerCase(),
      status: AssetStatus.fromApi(_text(json['status'])?.toLowerCase()),
      brand: _text(json['brand']),
      model: _text(json['model']),
      serialNumber: _text(json['serial_number']),
      ownerName: ownerName,
      warrantyUntil: _date(json['warranty_expiry']),
      lastCheckup: _date(json['last_checkup']),
      nextCheckup: _date(json['next_checkup']),
      notes: _text(json['notes']),
      assignedAt: _date(json['assigned_at']),
    );
  }

  /// The `assets` list of the `/assets/my` reply.
  static List<AssetModel> listFromMyAssets(Object? body, {String? ownerName}) {
    // One odd asset is skipped instead of hiding all of them.
    return parseRows(
      body is Map ? body['assets'] : null,
      (row) => AssetModel.fromMyAssetsJson(row, ownerName: ownerName),
    );
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// "2026-02-16" -> 16 Feb 2026 (a calendar date, no time zone).
  static DateTime? _date(Object? value) {
    final parsed = DateTime.tryParse(_text(value) ?? '');
    return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
