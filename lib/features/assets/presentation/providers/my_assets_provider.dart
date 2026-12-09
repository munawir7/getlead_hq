import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';

import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_summary.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';

/// Assets tab: the assets assigned to the logged-in staff member.
class MyAssetsProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetMyAssetsUseCase _getMyAssets;

  MyAssetsProvider(this._getMyAssets);

  List<AssetEntity> _assets = [];
  bool _hasLoaded = false;
  bool _isLoading = false;
  String? _error;

  List<AssetEntity> get assets => _assets;

  /// Total / Active / Needs care counts of my assets, as of today.
  AssetSummary get summary => AssetSummary.of(_assets, DateTime.now());
  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;

  /// The first load failed (nothing to show yet).
  String? get error => _error;

  /// The last refresh failed while the old list is still shown.
  String? _refreshError;
  String? get refreshError => _refreshError;

  /// [silent]: refresh without the skeleton; a failure keeps the old list.
  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    if (!silent) _error = null;
    notifyListeners();

    try {
      _assets = await _getMyAssets();
      _hasLoaded = true;
      _error = null;
      _refreshError = null;
    } catch (e) {
      final message = AppException.messageOf(e);
      if (_hasLoaded) {
        _refreshError = message;
      } else {
        _error = message;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
