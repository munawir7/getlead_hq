import '../../../../core/storage/token_storage.dart';
import '../../../../core/utils/date_helper.dart';
import '../../domain/entities/daily_report_entity.dart';
import '../../domain/repositories/daily_report_repository.dart';
import '../datasources/daily_report_remote_datasource.dart';

class DailyReportRepositoryImpl implements DailyReportRepository {
  final DailyReportRemoteDatasource remoteDatasource;
  final TokenStorage tokenStorage;

  const DailyReportRepositoryImpl(this.remoteDatasource, this.tokenStorage);

  @override
  Future<DailyReportEntity?> getMyReport(String date) async {
    final myName = await _myName();
    if (myName.isEmpty) return null;

    final reports = await remoteDatasource.getReportsByDate(date);
    return _findMine(reports, myName);
  }

  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async {
    final myName = await _myName();
    if (myName.isEmpty) return [];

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
          return _findMine(reports, myName);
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

  Future<String> _myName() async =>
      (await tokenStorage.readStaffName() ?? '').trim().toLowerCase();

  // Matching by name until the API returns a staff id on report rows.
  DailyReportEntity? _findMine(
    List<DailyReportEntity> reports,
    String myName,
  ) {
    for (final report in reports) {
      if (report.name.trim().toLowerCase() == myName) return report;
    }
    return null;
  }
}
