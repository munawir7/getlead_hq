import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';

/// One asset's detail page (one provider per opened page).
class AssetDetailProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetAssetDetailUseCase _getDetail;
  final int assetId;

  AssetDetailProvider(this._getDetail, this.assetId);

  AssetDetailEntity? _detail;
  bool _isLoading = false;
  String? _error;

  AssetDetailEntity? get detail => _detail;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      _detail = await _getDetail(assetId);
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
