import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/apply_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/cancel_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_leave_overview_usecase.dart';

class LeaveProvider extends ChangeNotifier with SafeChangeNotifier {
  final GetLeaveOverviewUseCase _getOverview;
  final ApplyLeaveUseCase _applyLeave;
  final CancelLeaveUseCase _cancelLeave;

  LeaveProvider(this._getOverview, this._applyLeave, this._cancelLeave);

  List<LeaveBalanceEntity> _balances = [];
  List<LeaveRequestEntity> _requests = [];
  bool _isLoading = false;
  String? _error;

  /// null = all statuses.
  LeaveStatus? _statusFilter;
  String _search = '';

  bool _isApplying = false;
  String? _actionError;

  /// Id of the request being cancelled (its Cancel button shows a spinner).
  int? _cancellingId;

  List<LeaveBalanceEntity> get balances => _balances;
  bool get isLoading => _isLoading;
  String? get error => _error;
  LeaveStatus? get statusFilter => _statusFilter;
  bool get hasAnyRequests => _requests.isNotEmpty;
  bool get isApplying => _isApplying;
  String? get actionError => _actionError;
  int? get cancellingId => _cancellingId;

  int get totalUsed => _balances.totalUsed;
  int get totalAllowance => _balances.totalAllowance;

  /// Requests after the status tab and search box are applied.
  List<LeaveRequestEntity> get requests {
    final query = _search.trim().toLowerCase();
    return _requests.where((r) {
      final matchesStatus = _statusFilter == null || r.status == _statusFilter;
      final matchesSearch =
          query.isEmpty ||
          r.leaveLabel.toLowerCase().contains(query) ||
          r.reason.toLowerCase().contains(query);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  // ---- Paging, like the web table ("Show 10", "Showing 1 to 10 of 23",
  // Previous / Next) ----

  /// Choices of the "Show" dropdown.
  static const List<int> pageSizeOptions = [10, 25, 50, 100];

  int _pageSize = pageSizeOptions.first;
  int _page = 1;

  int get pageSize => _pageSize;
  int get page => _page;

  int get pageCount {
    final count = requests.length;
    return count == 0 ? 1 : (count / _pageSize).ceil();
  }

  bool get hasPreviousPage => _page > 1;
  bool get hasNextPage => _page < pageCount;

  /// Requests on the current page.
  List<LeaveRequestEntity> get pageRequests {
    final all = requests;
    final start = (_page - 1) * _pageSize;
    if (start >= all.length) return const [];
    return all.sublist(start, math.min(start + _pageSize, all.length));
  }

  /// 1-based position of the first row on this page (0 when empty), for
  /// "Showing 1 to 10 of 23 entries" and the S.No numbers.
  int get firstEntry => requests.isEmpty ? 0 : (_page - 1) * _pageSize + 1;
  int get lastEntry => math.min(_page * _pageSize, requests.length);

  void setPageSize(int size) {
    if (size == _pageSize) return;
    _pageSize = size;
    _page = 1;
    notifyListeners();
  }

  void nextPage() {
    if (!hasNextPage) return;
    _page++;
    notifyListeners();
  }

  void previousPage() {
    if (!hasPreviousPage) return;
    _page--;
    notifyListeners();
  }

  LeaveBalanceEntity? balanceFor(String type) {
    for (final balance in _balances) {
      if (balance.type == type) return balance;
    }
    return null;
  }

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;

    _isLoading = !silent;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final overview = await _getOverview();
      _balances = overview.balances;
      _requests = overview.requests;
      _page = _page.clamp(1, pageCount); // keep the page valid after a refresh
      _error = null;
    } catch (e) {
      if (!silent) _error = AppException.messageOf(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(LeaveStatus? status) {
    if (status == _statusFilter) return;
    _statusFilter = status;
    _page = 1; // a new tab starts at the first page
    notifyListeners();
  }

  /// The search box text as typed ('' = no search). The box starts with it
  /// when the tab is opened again.
  String get searchQuery => _search;

  void search(String query) {
    _search = query;
    _page = 1;
    notifyListeners();
  }

  Future<bool> applyLeave({
    required String leaveType,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) async {
    if (_isApplying) return false;

    _isApplying = true;
    _actionError = null;
    notifyListeners();

    try {
      await _applyLeave(
        leaveType: leaveType,
        fromDate: fromDate,
        toDate: toDate,
        reason: reason,
        balance: balanceFor(leaveType),
      );
      await load(silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;
    } finally {
      _isApplying = false;
      notifyListeners();
    }
  }

  /// Cancels a pending request, then reloads the balances and the list.
  Future<bool> cancelLeave(LeaveRequestEntity request) async {
    if (_cancellingId != null) return false;

    _cancellingId = request.id;
    _actionError = null;
    notifyListeners();

    try {
      await _cancelLeave(request);
      await load(silent: true);
      return true;
    } catch (e) {
      _actionError = AppException.messageOf(e);
      return false;
    } finally {
      _cancellingId = null;
      notifyListeners();
    }
  }
}
