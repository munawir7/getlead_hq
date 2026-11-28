import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';

import '../../domain/entities/asset_entity.dart';
import '../../domain/entities/qr_label_entity.dart';
import '../../domain/usecases/qr_usecases.dart';

/// QR labels, mappings, scan lookup and mapping.
class QrProvider extends ChangeNotifier {
  final GetQrLabelsUseCase _getLabels;
  final FindAssetByQrUseCase _findAsset;
  final MapQrUseCase _mapQr;

  QrProvider(this._getLabels, this._findAsset, this._mapQr);

  List<QrLabelEntity> _labels = [];
  bool _isLoading = false;
  String? _error;

  /// null = all, true = mapped only, false = not mapped only.
  bool? _mappedFilter;

  bool _isWorking = false;
  String? _actionError;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLoaded => _labels.isNotEmpty;
  bool? get mappedFilter => _mappedFilter;
  int get totalLabels => _labels.length;

  /// True while a scan is being looked up or a label is being mapped.
  bool get isWorking => _isWorking;
  String? get actionError => _actionError;

  /// Labels per page on the QR Labels screen, like the web (200 = 4 pages).
  static const int labelsPerPage = 50;

  /// 1-based page of the QR Labels grid.
  int _page = 1;

  /// All labels matching the Mapped / Not mapped filter.
  List<QrLabelEntity> get labels => _mappedFilter == null
      ? _labels
      : _labels.where((l) => l.isMapped == _mappedFilter).toList();

  int get page => _page;

  int get pageCount {
    final count = labels.length;
    return count == 0 ? 1 : (count / labelsPerPage).ceil();
  }

  /// The 50 labels of the current page.
  List<QrLabelEntity> get pageLabels {
    final all = labels;
    final start = (_page - 1) * labelsPerPage;
    if (start >= all.length) return const [];
    return all.sublist(start, (start + labelsPerPage).clamp(0, all.length));
  }

  void setPage(int page) {
    final target = page.clamp(1, pageCount);
    if (target == _page) return;
    _page = target;
    notifyListeners();
  }

  List<QrLabelEntity> get mappings => _labels.where((l) => l.isMapped).toList();

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      _labels = await _getLabels();
      _page = _page.clamp(1, pageCount); // keep the page valid after a refresh
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setMappedFilter(bool? mapped) {
    if (mapped == _mappedFilter) return;
    _mappedFilter = mapped;
    _page = 1; // a new filter starts again at the first page
    notifyListeners();
  }

  /// Looks up a camera scan. Returns null on error (see [actionError]).
  Future<({String code, AssetEntity? asset})?> find(String rawScan) =>
      _run(() => _findAsset(rawScan));

  /// Maps a scanned label to [asset]. Returns the label code, or null on
  /// error (see [actionError]).
  Future<String?> mapQr({required String rawScan, required AssetEntity asset}) async {
    final code = await _run(() => _mapQr(rawScan: rawScan, asset: asset));
    if (code != null) await load(silent: true);
    return code;
  }

  Future<T?> _run<T>(Future<T> Function() action) async {
    if (_isWorking) return null;

    _isWorking = true;
    _actionError = null;
    notifyListeners();

    try {
      return await action();
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return null;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }
}
