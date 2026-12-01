import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_api_datasource.dart';
import 'package:getlead_hq/features/assets/data/models/asset_detail_model.dart';
import 'package:getlead_hq/features/assets/data/models/asset_model.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

class _FakeTokenStorage extends TokenStorage {
  const _FakeTokenStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> readStaffName() async => 'Munawir C';
}

/// Answers every request with [body] (or [statusCode]), without a network.
Dio _dioReturning(Object? body, {int statusCode = 200}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      final response = Response(requestOptions: options, data: body, statusCode: statusCode);
      if (statusCode >= 400) {
        handler.reject(DioException.badResponse(statusCode: statusCode, requestOptions: options, response: response));
      } else {
        handler.resolve(response);
      }
    },
  ));
  return dio;
}

/// Shape of the real `GET /api/assets/my` reply (30 Nov), made-up serial.
const _reply = {
  'ok': true,
  'assets': [
    {
      'id': 17,
      'asset_tag': 'GLA017',
      'name': 'Lenovo monitor',
      'type': 'monitor',
      'brand': 'Lenovo',
      'model': '90HX0006IN#M-ON',
      'serial_number': 'TEST-SERIAL-1',
      'status': 'active',
      'assigned_at': '2026-02-20',
      'warranty_expiry': null,
      'last_checkup': null,
      'next_checkup': null,
      'notes': 'INV-N-5561',
    },
    {
      'id': 26,
      'asset_tag': 'GLA026',
      'name': 'Hp keyboard',
      'type': 'Other',
      'brand': 'Hp',
      'model': '',
      'serial_number': '',
      'status': 'active',
      'assigned_at': '2026-02-16',
      'warranty_expiry': '2024-03-09',
      'last_checkup': null,
      'next_checkup': null,
      'notes': '',
    },
  ],
  'total': 2,
};


/// Shape of the real `GET /api/assets/17` reply (1 Dec), made-up owner and serial.
const _detailReply = {
  'ok': true,
  'asset': {
    'id': 17,
    'asset_tag': 'GLA017',
    'qr_code': null,
    'name': 'Lenovo monitor',
    'type': 'monitor',
    'brand': 'Lenovo',
    'model': '90HX0006IN#M-ON',
    'serial_number': 'TEST-SERIAL-1',
    'status': 'active',
    'assigned_to': 'Test Owner',
    'assigned_at': '2026-02-20',
    'purchase_date': '2018-11-21',
    'warranty_expiry': null,
    'warranty_active': null,
    'checkup_interval': 90,
    'last_checkup': null,
    'next_checkup': null,
    'notes': 'INV-N-5561',
    'remarks': '',
    'repairs': [],
    'checkups': [],
  },
};
void main() {
  group('AssetModel (GET /assets/my)', () {
    final assets = AssetModel.listFromMyAssets(_reply, ownerName: 'Munawir C');

    test('reads every field of the real reply', () {
      final monitor = assets.first;
      expect(monitor.id, 17);
      expect(monitor.tag, 'GLA017');
      expect(monitor.name, 'Lenovo monitor');
      expect(monitor.type, 'monitor');
      expect(monitor.brand, 'Lenovo');
      expect(monitor.model, '90HX0006IN#M-ON');
      expect(monitor.serialNumber, 'TEST-SERIAL-1');
      expect(monitor.status, AssetStatus.active);
      expect(monitor.assignedAt, DateTime(2026, 2, 20));
      expect(monitor.notes, 'INV-N-5561');
      expect(monitor.ownerName, 'Munawir C');
    });

    test('empty strings are "not set", type is one case', () {
      final keyboard = assets.last;
      expect(keyboard.type, 'other'); // "Other" on the web
      expect(keyboard.model, isNull);
      expect(keyboard.serialNumber, isNull);
      expect(keyboard.notes, isNull);
      expect(keyboard.warrantyUntil, DateTime(2024, 3, 9));
      expect(keyboard.isWarrantyExpired(DateTime(2026, 11, 30)), isTrue);
    });

    test('a reply without assets gives an empty list', () {
      expect(AssetModel.listFromMyAssets({'ok': true, 'assets': [], 'total': 0}), isEmpty);
      expect(AssetModel.listFromMyAssets({'ok': true}), isEmpty);
    });
  });

  group('AssetApiDatasource', () {

    test('My Assets comes from GET /assets/my, owned by me', () async {
      final ds = AssetApiDatasource(_dioReturning(_reply), const _FakeTokenStorage());

      final mine = await ds.getMyAssets();
      expect(mine.map((a) => a.tag), ['GLA017', 'GLA026']);
      expect(mine.every((a) => a.ownerName == 'Munawir C'), isTrue); // not "Unassigned"
    });

    test('opening one of my assets: GET /assets/{id}', () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
      dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        requests.add(options);
        final body = options.path == '/assets/17' ? _detailReply : _reply;
        handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
      }));
      final ds = AssetApiDatasource(dio, const _FakeTokenStorage());
      await ds.getMyAssets();

      final detail = await ds.getAssetDetail(17);

      expect(requests.last.path, '/assets/17');
      final a = detail.asset;
      expect(a.name, 'Lenovo monitor');
      expect(a.ownerName, 'Test Owner'); // assigned_to from the detail reply
      expect(a.purchaseDate, DateTime(2018, 11, 21));
      expect(a.checkupEveryDays, 90);
      expect(a.remarks, isNull); // ""
      expect(detail.assignments.single.staffName, 'Test Owner');
      expect(detail.assignments.single.assignedOn, DateTime(2026, 2, 20));
      expect(detail.repairs, isEmpty);
      expect(detail.checkups, isEmpty);
    });

    test('repairs and checkups rows (field names not confirmed yet)', () {
      final detail = AssetDetailModel.fromJson({
        'ok': true,
        'asset': {
          ..._detailReply['asset'] as Map<String, dynamic>,
          'repairs': [
            {'repair_date': '2025-05-01', 'issue': 'Screen flicker', 'cost': '1500.00', 'vendor': 'Test Service', 'status': 'completed'},
            {'date': 'unknown'},
          ],
          'checkups': [
            {'checkup_date': '2026-01-10', 'checked_by': 'Test Admin', 'condition': 'good', 'remarks': 'OK'},
          ],
        },
      });
      expect(detail.repairs.single.issue, 'Screen flicker');
      expect(detail.repairs.single.cost, 1500);
      expect(detail.checkups.single.checkedBy, 'Test Admin');
      expect(detail.checkups.single.date, DateTime(2026, 1, 10));
    });

    test('a server error becomes a readable AppException', () async {
      final ds = AssetApiDatasource(
        _dioReturning({'ok': false, 'error': 'Server error'}, statusCode: 500),
        const _FakeTokenStorage(),
      );
      expect(ds.getMyAssets(), throwsA(isA<AppException>()));
    });
  });
}
