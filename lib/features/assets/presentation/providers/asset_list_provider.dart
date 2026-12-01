import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_query.dart';
import '../../domain/usecases/asset_usecases.dart';

/// "View All" asset list: search, filters and load-more paging.
class AssetListProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetAssetsUseCase _getAssets;
  final GetAssetFilterOptionsUseCase _getFilterOptions;

  AssetListProvider(this._getAssets, this._getFilterOptions);

  List<AssetEntity> _items = [];
  int _total = 0;
  int _page = 0;
  bool _hasMore = false;
  AssetFilter _filter = const AssetFilter();
  AssetFilterOptions _options = const AssetFilterOptions(types: [], owners: {});

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  String? _loadMoreError;

  /// Increases with every new search so late answers from an older search
  /// (fast typing) are ignored.
  int _requestId = 0;

  List<AssetEntity> get items => _items;
  int get total => _total;
  bool get hasMore => _hasMore;
  AssetFilter get filter => _filter;
  AssetFilterOptions get options => _options;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  String? get loadMoreError => _loadMoreError;

  /// Loads page 1 for the current filter (and the dropdown options once).
  Future<void> load() async {
    final requestId = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _getAssets(filter: _filter),
        if (_options.types.isEmpty) _getFilterOptions(),
      ]);
      if (requestId != _requestId) return;

      final page = results[0] as AssetPage;
      _items = page.items;
      _total = page.total;
      _page = page.page;
      _hasMore = page.hasMore;
      if (results.length > 1) _options = results[1] as AssetFilterOptions;
    } catch (e) {
      if (requestId == _requestId) _error = AppException.messageOf(e);
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Appends the next page when the user scrolls near the end.
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading || _isLoadingMore) return;

    final requestId = _requestId;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _getAssets(filter: _filter, page: _page + 1);
      if (requestId != _requestId) return;
      _items = [..._items, ...page.items];
      _total = page.total;
      _page = page.page;
      _hasMore = page.hasMore;
    } catch (e) {
      if (requestId == _requestId) _loadMoreError = AppException.messageOf(e);
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> search(String query) async {
    if (query.trim() == _filter.query.trim()) return;
    await _apply(_filter.copyWith(query: query));
  }

  Future<void> setType(String? type) => _apply(_filter.copyWith(type: () => type));

  Future<void> setStatus(AssetStatus? status) => _apply(_filter.copyWith(status: () => status));

  Future<void> setOwner(String? owner) => _apply(_filter.copyWith(owner: () => owner));

  bool get hasDropdownFilters =>
      _filter.type != null || _filter.status != null || _filter.owner != null;

  /// Clears Type / Status / Owner. The search text stays, because it is
  /// still visible in the search box.
  Future<void> clearFilters() async {
    if (!hasDropdownFilters) return;
    await _apply(AssetFilter(query: _filter.query));
  }

  Future<void> _apply(AssetFilter filter) {
    _filter = filter;
    return load();
  }
}
