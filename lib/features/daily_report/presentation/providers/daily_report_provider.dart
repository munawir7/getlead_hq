import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/report_step.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_daily_report.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_recent_reports_usecase.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/submit_daily_report_usecase.dart';

/// Result of looking up my report for a date before opening the form.
typedef ReportLookup = ({bool ok, DailyReportEntity? report});

class DailyReportProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetMyDailyReportUseCase _getMyReport;
  final GetMyRecentReportsUseCase _getMyRecentReports;
  final SubmitDailyReportUseCase _submitReport;

  DailyReportProvider(this._getMyReport, this._getMyRecentReports, this._submitReport);

  List<DailyReportEntity> _recentReports = [];
  bool _isLoadingRecent = false;
  String? _recentError;

  bool _isOpening = false;
  bool _isSubmitting = false;
  String? _actionError;

  List<DailyReportEntity> get recentReports => _recentReports;
  bool get isLoadingRecent => _isLoadingRecent;
  String? get recentError => _recentError;

  /// True while checking if a report already exists for the chosen date.
  bool get isOpening => _isOpening;
  bool get isSubmitting => _isSubmitting;

  /// Reason the last lookup or submit failed, safe to show to the user.
  String? get actionError => _actionError;

  Future<void> loadRecent({bool silent = false}) async {
    if (_isLoadingRecent) return;

    _isLoadingRecent = !silent;
    if (!silent) _recentError = null;
    notifyListeners();

    try {
      _recentReports = await _getMyRecentReports();
      _recentError = null;
    } catch (e) {
      if (!silent) _recentError = AppException.messageOf(e);
    } finally {
      _isLoadingRecent = false;
      notifyListeners();
    }
  }

  /// Finds my report for [date] so the form can open in edit mode.
  /// Uses the recent list first to avoid an extra request.
  Future<ReportLookup> findMyReport(String date) async {
    for (final report in _recentReports) {
      if (report.date == date) return (ok: true, report: report);
    }

    _isOpening = true;
    _actionError = null;
    notifyListeners();

    try {
      final report = await _getMyReport(date);
      return (ok: true, report: report);
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return (ok: false, report: null);
    } finally {
      _isOpening = false;
      notifyListeners();
    }
  }

  Future<bool> submit({
    required String date,
    required List<ReportStep> steps,
    Map<String, String> values = const {},
    Map<String, List<Map<String, String>>> rows = const {},
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _submitReport(date: date, steps: steps, values: values, rows: rows);
      loadRecent(silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
