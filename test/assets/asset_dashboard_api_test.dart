import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/network/dio_client.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_api_datasource.dart';
import 'package:getlead_hq/features/assets/data/models/asset_summary_model.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

/// Shape of the real `/assets/api/dashboard` reply (30 Nov), lists trimmed.
const _reply = {
  'ok': true,
  'total': 144,
  'total_value': 523893.9799999997,
  'repair_cost': 0,
  'in_repair': 4,
  'checkups_due': 0,
  'expired_warranty': 8,
  'my_assets': [],
  'by_type': [
    {'type': 'networking', 'cnt': 23},
    {'type': 'other', 'cnt': 47},
    {'type': 'Monitor', 'cnt': 10},
  ],
  'by_status': [
    {'status': 'active', 'cnt': 137},
    {'status': 'in_repair', 'cnt': 4},
    {'status': 'maintenance', 'cnt': 3},
  ],
  'by_owner': [
    {'name': 'Test Person', 'cnt': 2},
  ],
};

class _FakeTokenStorage extends TokenStorage {
  String? token = 'test-token';

  _FakeTokenStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> readToken() async => token;

  @override
  Future<String?> readStaffName() async => 'Munawir C';

  @override
  Future<void> clearToken() async => token = null;
}

/// The real app Dio (with the session interceptor), answering every request
/// with [body] / [statusCode] instead of going to the network.
(Dio, List<RequestOptions>) _appDio(_FakeTokenStorage storage, Object? body,
    {int statusCode = 200, void Function()? onUnauthorized}) {
  final requests = <RequestOptions>[];
  final dio = DioClient.create(storage, onUnauthorized: onUnauthorized ?? () {});
  dio.httpClientAdapter = _FakeAdapter(body, statusCode, requests);
  return (dio, requests);
}

class _FakeAdapter implements HttpClientAdapter {
  final Object? body;
  final int statusCode;
  final List<RequestOptions> requests;

  _FakeAdapter(this.body, this.statusCode, this.requests);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final isJson = body is Map;
    return ResponseBody.fromString(
      isJson ? jsonEncode(body) : body.toString(),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [isJson ? 'application/json' : 'text/html'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('AssetSummaryModel (/assets/api/dashboard)', () {
    final summary = AssetSummaryModel.fromJson(_reply);

    test('the four web cards: 144 (137 active), ₹5.24L, 4 (₹0), 8', () {
      expect(summary.totalAssets, 144);
      expect(summary.activeAssets, 137);
      expect(summary.activeValue, closeTo(523893.98, 0.01));
      expect(summary.inRepair, 4);
      expect(summary.repairCost, 0);
      expect(summary.expiredWarranties, 8);
    });

    test('by type: biggest first, names as on the web', () {
      expect(summary.byType.map((e) => e.key), ['other', 'networking', 'Monitor']);
      expect(summary.byType.first.value, 47);
    });

    test('by status: Active 137, In repair 4, Maintenance 3', () {
      expect(summary.byStatus, {
        AssetStatus.active: 137,
        AssetStatus.inRepair: 4,
        AssetStatus.maintenance: 3,
      });
    });

    test('missing lists do not crash', () {
      final empty = AssetSummaryModel.fromJson({'ok': true});
      expect(empty.totalAssets, 0);
      expect(empty.byType, isEmpty);
      expect(empty.byStatus, isEmpty);
    });
  });

  group('AssetApiDatasource.getSummary', () {

    AssetApiDatasource datasource(Dio dio, _FakeTokenStorage storage) =>
        AssetApiDatasource(dio, storage);

    test('calls the web route with the app token and reads the numbers', () async {
      final storage = _FakeTokenStorage();
      final (dio, requests) = _appDio(storage, _reply);

      final summary = await datasource(dio, storage).getSummary();

      expect(summary.totalAssets, 144);
      expect(requests.single.uri.toString(), 'https://hq.getlead.co.uk/assets/api/dashboard');
      expect(requests.single.headers['Authorization'], 'Bearer test-token');
    });

    test('a 401 from this route shows a message but does NOT log the user out', () async {
      final storage = _FakeTokenStorage();
      var loggedOut = false;
      final (dio, _) = _appDio(storage, {'message': 'Unauthenticated.'},
          statusCode: 401, onUnauthorized: () => loggedOut = true);

      await expectLater(
        datasource(dio, storage).getSummary(),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.assetDashboardUnavailable)),
      );
      expect(loggedOut, isFalse);
      expect(storage.token, 'test-token');
    });

    test('a web login page (HTML) instead of JSON shows the same message', () async {
      final storage = _FakeTokenStorage();
      final (dio, _) = _appDio(storage, '<!DOCTYPE html><html>Login</html>');

      await expectLater(
        datasource(dio, storage).getSummary(),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.assetDashboardUnavailable)),
      );
    });

    test('other 401s (normal API) still end the session', () async {
      final storage = _FakeTokenStorage();
      var loggedOut = false;
      final (dio, _) = _appDio(storage, {'message': 'Unauthenticated.'},
          statusCode: 401, onUnauthorized: () => loggedOut = true);

      await expectLater(datasource(dio, storage).getMyAssets(), throwsA(isA<AppException>()));
      expect(loggedOut, isTrue);
    });
  });
}
