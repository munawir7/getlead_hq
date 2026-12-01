import '../../domain/entities/asset_detail_entity.dart';
import 'asset_model.dart';

/// `GET /api/assets/{id}` -> `{"ok": true, "asset": {..., "repairs": [], "checkups": []}}`.
///
/// Assignment history: the reply only has the current owner (`assigned_to`,
/// `assigned_at`), so that is the one row shown.
///
/// Repairs and checkups were empty in the sample reply (1 Dec), so their
/// field names are not confirmed yet; the usual names are read and a row
/// without a readable date is skipped.
class AssetDetailModel extends AssetDetailEntity {
  const AssetDetailModel({
    required super.asset,
    required super.assignments,
    required super.repairs,
    required super.checkups,
  });

  factory AssetDetailModel.fromJson(Map<String, dynamic> body) {
    final json = body['asset'] is Map<String, dynamic> ? body['asset'] as Map<String, dynamic> : body;
    final asset = AssetModel.fromDetailJson(json);
    final owner = asset.ownerName;
    final assignedAt = asset.assignedAt;

    return AssetDetailModel(
      asset: asset,
      assignments: [
        if (owner != null && assignedAt != null) AssetAssignmentEntity(staffName: owner, assignedOn: assignedAt),
      ],
      repairs: [
        for (final row in _rows(json['repairs']))
          if (_date(_first(row, ['repair_date', 'date', 'reported_at', 'created_at'])) case final date?)
            AssetRepairEntity(
              date: date,
              issue: _text(_first(row, ['issue', 'problem', 'description'])) ?? '',
              status: _text(row['status']) ?? '',
              cost: _double(_first(row, ['cost', 'repair_cost', 'amount'])),
              vendor: _text(_first(row, ['vendor', 'repaired_by', 'service_center'])),
              notes: _text(_first(row, ['notes', 'remarks'])),
            ),
      ]..sort((a, b) => b.date.compareTo(a.date)),
      checkups: [
        for (final row in _rows(json['checkups']))
          if (_date(_first(row, ['checkup_date', 'date', 'checked_at', 'created_at'])) case final date?)
            AssetCheckupEntity(
              date: date,
              checkedBy: _text(_first(row, ['checked_by', 'checked_by_name', 'staff_name'])) ?? '',
              condition: _text(_first(row, ['condition', 'status'])) ?? '',
              remarks: _text(_first(row, ['remarks', 'notes'])),
            ),
      ]..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  static Iterable<Map<String, dynamic>> _rows(Object? list) =>
      list is List ? list.whereType<Map<String, dynamic>>() : const [];

  static Object? _first(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      if (value != null && value.toString().trim().isNotEmpty) return value;
    }
    return null;
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static double? _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

  static DateTime? _date(Object? value) {
    final parsed = DateTime.tryParse(_text(value) ?? '');
    return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
