import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../../domain/usecases/asset_usecases.dart';

class AssetDashboardProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetAssetDashboardUseCase _getDashboard;

  AssetDashboardProvider(this._getDashboard);

  AssetSummaryEntity? _summary;
  String? _summaryError;
  List<AssetEntity> _myAssets = [];
  bool _hasLoaded = false;
  bool _isLoading = false;
  bool? _rerunWithSummary;
  String? _error;

  /// Dashboard numbers and charts; null if they could not be loaded.
  AssetSummaryEntity? get summary => _summary;

  /// Why the numbers could not be loaded (My Assets may still be shown).
  String? get summaryError => _summaryError;
  List<AssetEntity> get myAssets => _myAssets;
  bool get isLoading => _isLoading;

  /// The page could not load at all (My Assets failed).
  String? get error => _error;
  bool get hasLoaded => _hasLoaded;

  /// [withSummary] false for staff: they see only their own assets, not the
  /// company-wide overview.
  Future<void> load({bool silent = false, bool withSummary = true}) async {
    if (_isLoading) {
      // Asked again while loading (for example the role arrived and the page
      // switched between staff and admin): run once more when this one ends.
      _rerunWithSummary = withSummary;
      return;
    }

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final dashboard = await _getDashboard(withSummary: withSummary);
      // Keep the last good numbers if a silent refresh fails.
      if (dashboard.summary != null || !silent) _summary = dashboard.summary;
      _summaryError = _summary == null ? dashboard.summaryError : null;
      _myAssets = dashboard.myAssets;
      _hasLoaded = true;
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    final rerun = _rerunWithSummary;
    if (rerun != null) {
      _rerunWithSummary = null;
      await load(silent: true, withSummary: rerun);
    }
  }
}
