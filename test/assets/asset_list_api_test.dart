import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_api_datasource.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_query.dart';

const _storage = TokenStorage(FlutterSecureStorage());

Map<String, dynamic> _asset(int id, {String type = 'mobile', String? owner}) => {
      'id': id,
      'asset_tag': 'GLA${id.toString().padLeft(3, '0')}',
      'name': 'Test asset $id',
      'type': type,
      'status': 'active',
      'assigned_to': owner,
    };

(AssetApiDatasource, List<RequestOptions>) _ds({int count = 60}) {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    requests.add(options);
    final Object body = switch (options.path) {
      '/staff' => {
          'ok': true,
          'staff': [
            {'id': 12, 'name': 'Zara Test', 'active': true},
            {'id': 7, 'name': 'Anil Test', 'active': 1},
            {'id': 9, 'name': 'Old Test', 'active': false},
          ],
        },
      _ => {
          'ok': true,
          'assets': [
            for (var i = 1; i <= count; i++) _asset(i, type: i.isEven ? 'Mobile' : 'laptop', owner: 'Zara Test'),
          ],
          'total': count,
        },
    };
    handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
  }));
  return (AssetApiDatasource(dio, _storage), requests);
}

void main() {
  test('sends search, type, status and assigned_to (staff id) to GET /assets', () async {
    final (ds, requests) = _ds();

    await ds.getAssets(
      filter: const AssetFilter(query: ' samsung ', type: 'mobile', status: AssetStatus.active, owner: '12'),
      page: 1,
      pageSize: 25,
    );

    expect(requests.single.path, '/assets');
    expect(requests.single.queryParameters, {
      'search': 'samsung',
      'type': 'mobile',
      'status': 'active',
      'assigned_to': '12',
    });
  });

  test('no filters: no query parameters', () async {
    final (ds, requests) = _ds();
    await ds.getAssets(filter: const AssetFilter(), page: 1, pageSize: 25);
    expect(requests.single.queryParameters, isEmpty);
  });

  test('25 at a time from one request; a new filter asks again', () async {
    final (ds, requests) = _ds(count: 60);
    const filter = AssetFilter();

    final p1 = await ds.getAssets(filter: filter, page: 1, pageSize: 25);
    final p2 = await ds.getAssets(filter: filter, page: 2, pageSize: 25);
    final p3 = await ds.getAssets(filter: filter, page: 3, pageSize: 25);

    expect(p1.items.length, 25);
    expect(p1.total, 60);
    expect(p1.hasMore, isTrue);
    expect(p2.items.first.id, 26);
    expect(p3.items.length, 10);
    expect(p3.hasMore, isFalse);
    expect(requests.length, 1);

    await ds.getAssets(filter: const AssetFilter(type: 'laptop'), page: 1, pageSize: 25);
    expect(requests.length, 2);
  });

  test('list rows: owner name from assigned_to, type in one case', () async {
    final (ds, _) = _ds(count: 2);
    final page = await ds.getAssets(filter: const AssetFilter(), page: 1, pageSize: 25);
    expect(page.items.first.ownerName, 'Zara Test');
    expect(page.items.map((a) => a.type), ['laptop', 'mobile']);
  });

  test('filter options: types from the assets, owners = staff id -> name (active, A–Z)', () async {
    final (ds, _) = _ds(count: 4);
    final options = await ds.getFilterOptions();

    expect(options.types, ['laptop', 'mobile']);
    expect(options.owners, {'7': 'Anil Test', '12': 'Zara Test'});
    expect(options.owners.keys.toList(), ['7', '12']);
  });
}
