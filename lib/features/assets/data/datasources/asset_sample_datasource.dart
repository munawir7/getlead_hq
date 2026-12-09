import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_datasource.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:intl/intl.dart';

/// Temporary in-memory assets so the Assets tab can be built and tested
/// in tests. Generic placeholder names only; one asset is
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
  List<AssetEntity>? _assets;

  AssetSampleDatasource(this._tokenStorage);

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

      assets.add(
        AssetEntity(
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
        ),
      );
    }
    return assets;
  }

  @override
  Future<List<AssetEntity>> getMyAssets() async {
    await Future.delayed(_latency);
    final myName = (await _tokenStorage.readStaffName() ?? '').trim().toLowerCase();
    if (myName.isEmpty) return [];
    return (await _all()).where((a) => a.ownerName?.trim().toLowerCase() == myName).toList();
  }

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) async {
    await Future.delayed(_latency);
    final asset = (await _all()).where((a) => a.id == id).firstOrNull;
    if (asset == null) throw const AppException(AppStrings.unknowError, statusCode: 404);

    return AssetDetailEntity(asset: asset);
  }
}
