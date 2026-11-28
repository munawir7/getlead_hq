import 'asset_entity.dart';

class AssetAssignmentEntity {
  final String staffName;
  final DateTime assignedOn;

  /// null while the staff member still has the asset.
  final DateTime? returnedOn;

  const AssetAssignmentEntity({required this.staffName, required this.assignedOn, this.returnedOn});

  bool get isCurrent => returnedOn == null;
}

class AssetRepairEntity {
  final DateTime date;
  final String issue;
  final double? cost;
  final String? vendor;
  final String status;
  final String? notes;

  const AssetRepairEntity({
    required this.date,
    required this.issue,
    required this.status,
    this.cost,
    this.vendor,
    this.notes,
  });
}

class AssetCheckupEntity {
  final DateTime date;
  final String checkedBy;
  final String condition;
  final String? remarks;

  const AssetCheckupEntity({
    required this.date,
    required this.checkedBy,
    required this.condition,
    this.remarks,
  });
}

/// Everything on the web asset detail page.
class AssetDetailEntity {
  final AssetEntity asset;
  final List<AssetAssignmentEntity> assignments;
  final List<AssetRepairEntity> repairs;
  final List<AssetCheckupEntity> checkups;

  const AssetDetailEntity({
    required this.asset,
    required this.assignments,
    required this.repairs,
    required this.checkups,
  });
}
