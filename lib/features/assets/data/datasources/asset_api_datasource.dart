import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/safe_api_call.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_query.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../models/asset_detail_model.dart';
import '../models/asset_model.dart';
import '../models/asset_summary_model.dart';
import 'asset_datasource.dart';

/// Assets from the live API.
///
/// Connected:
/// - `GET /api/assets/my` (My Assets)
/// - `GET /api/assets` with filters (All Assets, admins only)
/// - `GET /api/assets/{id}` (details)
/// - `GET /api/staff` (owner filter names)
/// - `GET /assets/api/dashboard` (numbers and charts; web route)
class AssetApiDatasource implements AssetDatasource {
  final Dio dio;
  final TokenStorage tokenStorage;

  /// The last filtered list from `/assets` and the filters it was for.
  List<AssetEntity> _list = const [];
  String? _listKey;

  AssetApiDatasource(this.dio, this.tokenStorage);

  @override
  Future<List<AssetEntity>> getMyAssets() {
    return safeApiCall(() async {
      final response = await dio.get(ApiConstants.myAssets);
      // Every asset in this reply is mine, so the owner is the logged-in user.
      final me = await tokenStorage.readStaffName();
      final assets = AssetModel.listFromMyAssets(response.data, ownerName: me);
      return assets;
    });
  }

  /// `GET /api/assets/{id}` -> `{"ok": true, "asset": {...}}`.
  @override
  Future<AssetDetailEntity> getAssetDetail(int id) {
    return safeApiCall(() async {
      final response = await dio.get(ApiConstants.assetDetail(id));
      return AssetDetailModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Dashboard numbers and charts, from the same web route the web Assets
  /// page uses (`/assets/api/dashboard`, outside `/api`). If that route
  /// does not accept the app token, a 401 must not log the user out: the
  /// Assets tab shows the error instead.
  @override
  Future<AssetSummaryEntity> getSummary() {
    return safeApiCall(() async {
      final Response<dynamic> response;
      try {
        response = await dio.get(
          ApiConstants.assetsDashboard,
          options: Options(extra: {DioClient.keepSessionOn401: true}),
        );
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        // 3xx: the web route redirects to its login page (redirects are not
        // followed, so the token never goes anywhere else).
        if (code == 401 || code == 403 || (code != null && code >= 300 && code < 400)) {
          throw const AppException(AppStrings.assetDashboardUnavailable);
        }
        rethrow;
      }
      final data = response.data;
      // A web login page (HTML) instead of JSON means the token was not accepted.
      if (data is! Map<String, dynamic>) {
        throw const AppException(AppStrings.assetDashboardUnavailable);
      }
      return AssetSummaryModel.fromJson(data);
    });
  }

  /// All assets (admins only): `GET /api/assets` with the filters
  /// `search`, `type`, `status` and `assigned_to` (a staff id).
  ///
  /// The reply is read as `{"assets": [...]}` (or `data`). The whole
  /// filtered list is fetched once and shown 25 at a time ("Load more"), so
  /// it works whether or not the server pages its reply. A new search or
  /// filter, or a refresh (page 1), asks the server again.
  @override
  Future<AssetPage> getAssets({required AssetFilter filter, required int page, required int pageSize}) async {
    final query = <String, dynamic>{
      if (filter.query.trim().isNotEmpty) 'search': filter.query.trim(),
      if (filter.type != null) 'type': filter.type,
      if (filter.status != null) 'status': filter.status!.apiValue,
      if (filter.owner != null) 'assigned_to': filter.owner,
    };
    final key = query.toString();
    if (page == 1 || _listKey != key) {
      _list = await safeApiCall(() async {
        final response = await dio.get(ApiConstants.assets, queryParameters: query);
        return _assetRows(response.data).map(AssetModel.fromDetailJson).toList();
      });
      _listKey = key;
    }
    final all = _list;
    final start = (page - 1) * pageSize;
    return AssetPage(
      items: start >= all.length ? const [] : all.skip(start).take(pageSize).toList(),
      total: all.length,
      page: page,
      pageSize: pageSize,
    );
  }

  /// Type options from the assets themselves; owner options from the staff
  /// directory (`GET /api/staff`: id -> name), because `assigned_to` takes
  /// the staff id.
  @override
  Future<AssetFilterOptions> getFilterOptions() => safeApiCall(() async {
    final results = await Future.wait([
      dio.get(ApiConstants.assets).then((r) => _assetRows(r.data)),
      dio.get(ApiConstants.staff).then((r) => r.data),
    ]);
    final assets = results[0] as List<Map<String, dynamic>>;
    final types = {
      for (final row in assets)
        if ((row['type']?.toString().trim() ?? '').isNotEmpty) row['type'].toString().trim().toLowerCase(),
    }.toList()
      ..sort();

    final owners = <String, String>{};
    for (final person in _rows(results[1], const ['staff', 'data', 'team'])) {
      final id = person['id'];
      final name = person['name']?.toString().trim() ?? '';
      if (id == null || name.isEmpty || person['active'] == false || person['active'] == 0) continue;
      owners['$id'] = name;
    }
    final sortedOwners = Map.fromEntries(
      owners.entries.toList()..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase())),
    );
    return AssetFilterOptions(types: types, owners: sortedOwners);
  });

  static List<Map<String, dynamic>> _assetRows(Object? body) => _rows(body, const ['assets', 'data']);

  /// The list in `[...]`, `{"<key>": [...]}` or `{"data": {"data": [...]}}`.
  static List<Map<String, dynamic>> _rows(Object? body, List<String> keys) {
    Object? list = body;
    for (var depth = 0; depth < 2 && list is Map; depth++) {
      final map = list;
      list = keys.map((k) => map[k]).firstWhere((v) => v != null, orElse: () => null);
    }
    return list is List ? list.whereType<Map<String, dynamic>>().toList() : [];
  }
}
