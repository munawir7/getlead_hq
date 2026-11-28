import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/usecases/qr_usecases.dart';

/// One asset's detail page. Created per page, so opening an asset from a
/// scan on top of another asset page keeps both pages correct.
class AssetDetailProvider extends ChangeNotifier {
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
