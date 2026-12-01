import '../../../../core/storage/token_storage.dart';
import '../../../../core/utils/date_helper.dart';
import '../../domain/entities/daily_report_entity.dart';
import '../../domain/repositories/daily_report_repository.dart';
import '../datasources/daily_report_remote_datasource.dart';

/// The logged-in staff member, as used to find their own report rows.
typedef _Me = ({String name, String role});

class DailyReportRepositoryImpl implements DailyReportRepository {
  final DailyReportRemoteDatasource remoteDatasource;
  final TokenStorage tokenStorage;

  const DailyReportRepositoryImpl(this.remoteDatasource, this.tokenStorage);

  @override
  Future<DailyReportEntity?> getMyReport(String date) async {
    final me = await _me();
    if (me.name.isEmpty) return null;

    final reports = await remoteDatasource.getReportsByDate(date);
    return _findMine(reports, me);
  }

  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async {
    final me = await _me();
    if (me.name.isEmpty) return [];

    // There is no "my reports" endpoint yet, so read each day's summary
    // in parallel and keep only my report. A failed day is skipped; the
    // list fails only when every day fails.
    final today = DateTime.now();
    final dates = List.generate(
      days,
      (i) => toApiDate(today.subtract(Duration(days: i))),
    );

    Object? firstError;
    final results = await Future.wait(
      dates.map((date) async {
        try {
          final reports = await remoteDatasource.getReportsByDate(date);
          return _findMine(reports, me);
        } catch (e) {
          firstError ??= e;
          return null;
        }
      }),
    );

    final mine = results.whereType<DailyReportEntity>().toList();
    if (mine.isEmpty && firstError != null) throw firstError!;

    mine.sort((a, b) => b.date.compareTo(a.date));
    return mine;
  }

  @override
  Future<void> submitReport({
    required String date,
    required String tasks,
    required String decisions,
    required String notes,
  }) {
    return remoteDatasource.submitReport(
      date: date,
      tasks: tasks,
      decisions: decisions,
      notes: notes,
    );
  }

  Future<_Me> _me() async => (
        name: _normalize(await tokenStorage.readStaffName()),
        role: _normalize(await tokenStorage.readStaffRole()),
      );

  static String _normalize(String? value) => (value ?? '').trim().toLowerCase();

  /// Finds my row in one day's reports. The rows have no staff id yet
  /// (backend question 2.4), so:
  /// 1. match by name;
  /// 2. if several people share my name, keep only those with my role;
  /// 3. if it is still not exactly one row, return nothing — better to show
  ///    no report than someone else's.
  DailyReportEntity? _findMine(List<DailyReportEntity> reports, _Me me) {
    final sameName = reports.where((r) => _normalize(r.name) == me.name).toList();
    if (sameName.length == 1) return sameName.single;
    if (sameName.isEmpty || me.role.isEmpty) return null;

    final sameNameAndRole = sameName.where((r) => _normalize(r.role) == me.role).toList();
    return sameNameAndRole.length == 1 ? sameNameAndRole.single : null;
  }
}
