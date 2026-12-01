import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_query.dart';
import '../../domain/entities/asset_summary_entity.dart';
import 'asset_datasource.dart';

/// Temporary in-memory assets so the Assets tab can be built and tested
/// before the API is connected. Generic placeholder names only; one asset is
/// assigned to the logged-in user so "My Assets" has something to show.
/// Do not ship with this enabled.
class AssetSampleDatasource implements AssetDatasource {
  static const Duration _latency = Duration(milliseconds: 400);
  static const int _count = 60;
  static const int _checkupEveryDays = 90;
  static final DateFormat _slashDate = DateFormat('dd/MM/yyyy');

  static const Map<String, List<String>> _namesByType = {
    'laptop': ['Dell Latitude 5420', 'Lenovo ThinkPad E14', 'HP ProBook 440'],
    'mobile': ['Samsung Galaxy A54', 'Redmi Note 12', 'Type-C Charger with Cable'],
    'networking': ['TP-Link Router', 'SSD 240 GB', 'RAM 8GB DDR4', 'HDMI to VGA Converter'],
    'monitor': ['LG 24 inch Monitor', 'Samsung 27 inch Monitor'],
    'printer': ['Canon G2010 Printer', 'HP LaserJet 1020'],
    'keyboard': ['Logitech K120 Keyboard', 'Dell USB Keyboard'],
    'mouse': ['Logitech M90 Mouse', 'Dell Wireless Mouse'],
    'other': ['Wireless Headset', 'Office Chair', 'Pen Drive 64GB', 'Webcam HD'],
  };

  final TokenStorage _tokenStorage;
  final DateTime Function() _now;
  List<AssetEntity>? _assets;

  AssetSampleDatasource(this._tokenStorage, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  Future<List<AssetEntity>> _all() async => _assets ??= await _build();

  Future<List<AssetEntity>> _build() async {
    final myName = await _tokenStorage.readStaffName() ?? '';
    final types = _namesByType.keys.toList();
    final assets = <AssetEntity>[];

    for (var i = 1; i <= _count; i++) {
      final type = types[i % types.length];
      final names = _namesByType[type]!;
      final fullName = names[i % names.length];
      final words = fullName.split(' ');
      final purchase = DateTime(2019, 1, 1).add(Duration(days: i * 40));
      final lastCheckup = i % 5 == 0 ? purchase.add(const Duration(days: 90)) : null;

      assets.add(AssetEntity(
        id: i,
        tag: 'AST-${i.toString().padLeft(3, '0')}',
        name: fullName.toUpperCase(),
        type: type,
        brand: words.first.toUpperCase(),
        model: words.length > 1 ? words[1].toUpperCase() : null,
        serialNumber: 'SN${(100000 + i * 7919).toString()}',
        ownerName: i == 5 && myName.isNotEmpty
            ? myName
            : (i % 3 == 0 ? 'Staff Member ${(i % 5) + 1}' : null),
        purchaseDate: purchase,
        purchaseValue: 1500 + (i * 1373 % 60000).toDouble(),
        vendor: 'Sample Vendor ${(i % 3) + 1}',
        warrantyUntil: purchase.add(const Duration(days: 365 * 2)),
        status: i % 17 == 0
            ? AssetStatus.inRepair
            : (i % 23 == 0 ? AssetStatus.maintenance : AssetStatus.active),
        remarks: i % 4 == 0 ? '1 year warranty' : null,
        // Same format staff type on the web: invoice number, then the date.
        notes: i % 4 == 0
            ? 'INVOICE : ${601177400 + i} / DATE : ${_slashDate.format(purchase)}'
            : null,
        lastCheckup: lastCheckup,
        nextCheckup: lastCheckup?.add(const Duration(days: _checkupEveryDays)),
        checkupEveryDays: _checkupEveryDays,
      ));
    }
    return assets;
  }

  @override
  Future<AssetSummaryEntity> getSummary() async {
    await Future.delayed(_latency);
    final assets = await _all();
    final active = assets.where((a) => a.status == AssetStatus.active);

    final byType = <String, int>{};
    final byStatus = <AssetStatus, int>{};
    for (final a in assets) {
      byType[a.type] = (byType[a.type] ?? 0) + 1;
      byStatus[a.status] = (byStatus[a.status] ?? 0) + 1;
    }
    final sortedTypes = byType.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return AssetSummaryEntity(
      totalAssets: assets.length,
      activeAssets: active.length,
      activeValue: active.fold(0, (sum, a) => sum + (a.purchaseValue ?? 0)),
      inRepair: byStatus[AssetStatus.inRepair] ?? 0,
      repairCost: 0,
      expiredWarranties: assets.where((a) => a.isWarrantyExpired(_now())).length,
      byType: sortedTypes,
      byStatus: byStatus,
    );
  }

  @override
  Future<List<AssetEntity>> getMyAssets() async {
    await Future.delayed(_latency);
    final myName = (await _tokenStorage.readStaffName() ?? '').trim().toLowerCase();
    if (myName.isEmpty) return [];
    return (await _all()).where((a) => a.ownerName?.trim().toLowerCase() == myName).toList();
  }

  @override
  Future<AssetPage> getAssets({
    required AssetFilter filter,
    required int page,
    required int pageSize,
  }) async {
    await Future.delayed(_latency);
    final query = filter.query.trim().toLowerCase();

    final matches = (await _all()).where((a) {
      final matchesQuery = query.isEmpty ||
          [a.name, a.brand, a.serialNumber, a.tag]
              .any((field) => field?.toLowerCase().contains(query) ?? false);
      return matchesQuery &&
          (filter.type == null || a.type == filter.type) &&
          (filter.status == null || a.status == filter.status) &&
          (filter.owner == null || a.ownerName == filter.owner);
    }).toList()
      ..sort((a, b) => b.id.compareTo(a.id)); // newest first, like the web

    final start = (page - 1) * pageSize;
    return AssetPage(
      items: start >= matches.length ? [] : matches.skip(start).take(pageSize).toList(),
      total: matches.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<AssetFilterOptions> getFilterOptions() async {
    await Future.delayed(_latency);
    final assets = await _all();
    return AssetFilterOptions(
      types: (assets.map((a) => a.type).toSet().toList()..sort()),
      owners: {for (final name in assets.map((a) => a.ownerName).whereType<String>().toSet().toList()..sort()) name: name},
    );
  }

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) async {
    await Future.delayed(_latency);
    final asset = (await _all()).where((a) => a.id == id).firstOrNull;
    if (asset == null) throw const AppException(AppStrings.unknowError, statusCode: 404);

    final purchase = asset.purchaseDate ?? DateTime(2020);
    final owner = asset.ownerName;
    final assignments = <AssetAssignmentEntity>[
      if (owner != null && id % 6 == 0)
        AssetAssignmentEntity(
          staffName: 'Staff Member ${(id % 4) + 1}',
          assignedOn: purchase.add(const Duration(days: 1)),
          returnedOn: purchase.add(const Duration(days: 120)),
        ),
      if (owner != null)
        AssetAssignmentEntity(
          staffName: owner,
          assignedOn: purchase.add(Duration(days: id % 6 == 0 ? 121 : 1)),
        ),
    ];

    final today = _now();
    return AssetDetailEntity(
      asset: asset,
      assignments: assignments.reversed.toList(), // newest first
      repairs: [
        if (asset.status == AssetStatus.inRepair)
          AssetRepairEntity(
            date: today.subtract(const Duration(days: 10)),
            issue: 'Not powering on',
            cost: 0,
            vendor: 'Local service centre',
            status: 'In progress',
          ),
      ],
      checkups: [
        if (asset.lastCheckup != null)
          AssetCheckupEntity(
            date: asset.lastCheckup!,
            checkedBy: 'Admin',
            condition: 'Good',
            remarks: 'Working fine',
          ),
      ],
    );
  }
}
