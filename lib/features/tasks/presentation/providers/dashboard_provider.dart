import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/tasks/domain/entities/dashboard_summary_entity.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_my_summary_usecase.dart';

enum DashboardStatus  {
  initial, loading, success, failure
}

class DashboardProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetMySummaryUseCase _getMySummmaryUsecase;

  DashboardProvider(this._getMySummmaryUsecase);

  DashboardStatus _status = DashboardStatus.initial;
  DashboardSummaryEntity? _summary; 
  String? _errorMessage;

  DashboardStatus get status => _status;
  DashboardSummaryEntity? get summary => _summary;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == DashboardStatus.loading;

  Future<void> loadSummary() async {
    if (isLoading) return;

    _status = DashboardStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _summary = await _getMySummmaryUsecase();
      _status = DashboardStatus.success;
    } catch (e) {
      _status = DashboardStatus.failure;
      _errorMessage = AppException.messageOf(e);

    }
    notifyListeners();
  }
}