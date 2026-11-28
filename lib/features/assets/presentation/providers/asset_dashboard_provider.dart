import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../../domain/usecases/asset_usecases.dart';

class AssetDashboardProvider extends ChangeNotifier {
  final GetAssetDashboardUseCase _getDashboard;

  AssetDashboardProvider(this._getDashboard);

  AssetSummaryEntity? _summary;
  List<AssetEntity> _myAssets = [];
  bool _isLoading = false;
  String? _error;

  AssetSummaryEntity? get summary => _summary;
  List<AssetEntity> get myAssets => _myAssets;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLoaded => _summary != null;

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final dashboard = await _getDashboard();
      _summary = dashboard.summary;
      _myAssets = dashboard.myAssets;
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
