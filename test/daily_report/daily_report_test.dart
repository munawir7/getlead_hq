import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/features/daily_report/data/datasources/daily_report_remote_datasource.dart';
import 'package:getlead_hq/features/daily_report/data/models/daily_report_model.dart';
import 'package:getlead_hq/features/daily_report/data/repositories/daily_report_repository_impl.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/submit_daily_report_usecase.dart';

class _FakeTokenStorage extends TokenStorage {
  _FakeTokenStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> readStaffName() async => 'Munawir C';

  @override
  Future<String?> readStaffRole() async => 'junior_flutter_developer';
}

class _FakeDatasource extends DailyReportRemoteDatasource {
  final Map<String, List<DailyReportModel>> byDate;
  final Set<String> failingDates;

  _FakeDatasource(this.byDate, {this.failingDates = const {}}) : super(Dio());

  @override
  Future<List<DailyReportModel>> getReportsByDate(String date) async {
    if (failingDates.contains(date)) {
      throw const AppException('No internet connection.');
    }
    return byDate[date] ?? [];
  }
}

DailyReportModel _report(String date, String name, {String role = 'dev', String tasks = 't'}) =>
    DailyReportModel.fromJson(
      {'id': 1, 'name': name, 'role': role, 'report_data': '{"tasks":"$tasks"}', 'time': '5:30 PM'},
      date: date,
    );

void main() {
  submitRulesTests();

  group('DailyReportModel', () {
    test('decodes report_data sent as a JSON string', () {
      final model = DailyReportModel.fromJson({
        'id': 7,
        'name': 'Munawir C',
        'role': 'dev',
        'report_data': '{"tasks":"Built login","decisions":"Use Provider","notes":"-"}',
        'time': '5:30 PM',
      }, date: '2026-11-24');

      expect(model.tasks, 'Built login');
      expect(model.decisions, 'Use Provider');
      expect(model.notes, '-');
      expect(model.reportDate, DateTime(2026, 11, 24));
    });

    test('broken report_data gives empty fields instead of crashing', () {
      final model = DailyReportModel.fromJson(
        {'id': 1, 'name': 'A', 'report_data': '{not json'},
        date: '2026-11-24',
      );
      expect(model.tasks, isEmpty);
    });
  });

  group('formatReportTime', () {
    test('shows the 12-hour time the report summary sends', () {
      expect(formatReportTime('5:30 PM'), '5:30 PM');
      expect(formatReportTime('01:00 PM'), '01:00 PM');
      expect(formatReportTime(' 5: 30pm '), '5:30 PM');
      expect(formatReportTime('9:05 a.m.'), '9:05 AM');
      expect(formatReportTime('13:30 PM'), '13:30 PM'); // invalid: left as sent
    });

    test('still converts other time shapes', () {
      expect(formatReportTime('17:54:00'), '05:54 PM');
      expect(formatReportTime('09:05'), '09:05 AM');
      expect(formatReportTime('2026-11-24 17:54:00'), '05:54 PM');
    });

    test('falls back to the raw value for unknown formats', () {
      expect(formatReportTime('yesterday'), 'yesterday');
      expect(formatReportTime(''), '');
    });
  });

  group('DailyReportRepositoryImpl.getMyRecentReports', () {
    final today = toApiDate(DateTime.now());
    final yesterday = toApiDate(DateTime.now().subtract(const Duration(days: 1)));

    test('keeps only my reports, newest first', () async {
      final repo = DailyReportRepositoryImpl(
        _FakeDatasource({
          yesterday: [_report(yesterday, 'Someone Else'), _report(yesterday, 'munawir c ')],
          today: [_report(today, 'Munawir C')],
        }),
        _FakeTokenStorage(),
      );

      final reports = await repo.getMyRecentReports(days: 7);

      expect(reports.map((r) => r.date), [today, yesterday]);
    });

    test('skips a failed day when other days load', () async {
      final repo = DailyReportRepositoryImpl(
        _FakeDatasource({today: [_report(today, 'Munawir C')]}, failingDates: {yesterday}),
        _FakeTokenStorage(),
      );

      expect((await repo.getMyRecentReports(days: 2)).length, 1);
    });

    test('throws when every day fails', () async {
      final repo = DailyReportRepositoryImpl(
        _FakeDatasource({}, failingDates: {today, yesterday}),
        _FakeTokenStorage(),
      );

      expect(repo.getMyRecentReports(days: 2), throwsA(isA<AppException>()));
    });
  });

  group('DailyReportRepositoryImpl.getMyReport (same name → check role)', () {
    final today = toApiDate(DateTime.now());

    DailyReportRepositoryImpl repoWith(List<DailyReportModel> rows) =>
        DailyReportRepositoryImpl(_FakeDatasource({today: rows}), _FakeTokenStorage());

    test('a unique name is found even if the role text differs', () async {
      final repo = repoWith([
        _report(today, 'Someone Else', role: 'junior_flutter_developer'),
        _report(today, 'Munawir C', role: 'dev', tasks: 'mine'),
      ]);

      expect((await repo.getMyReport(today))?.tasks, 'mine');
    });

    test('two people with my name: picks the one with my role', () async {
      final repo = repoWith([
        _report(today, 'Munawir C', role: 'sales_rep', tasks: 'salesman'),
        _report(today, ' munawir c', role: 'Junior_Flutter_Developer', tasks: 'mine'),
      ]);

      expect((await repo.getMyReport(today))?.tasks, 'mine');
    });

    test('same name and same role: shows nothing rather than a wrong report', () async {
      final repo = repoWith([
        _report(today, 'Munawir C', role: 'junior_flutter_developer', tasks: 'a'),
        _report(today, 'Munawir C', role: 'junior_flutter_developer', tasks: 'b'),
      ]);

      expect(await repo.getMyReport(today), isNull);
    });

    test('same name but none with my role: shows nothing', () async {
      final repo = repoWith([
        _report(today, 'Munawir C', role: 'sales_rep'),
        _report(today, 'Munawir C', role: 'support'),
      ]);

      expect(await repo.getMyReport(today), isNull);
    });
  });
}

/// Remembers what was submitted, so tests can check optional fields.
class _RecordingReportRepository implements DailyReportRepository {
  Map<String, String>? submitted;

  @override
  Future<DailyReportEntity?> getMyReport(String date) async => null;

  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async => [];

  @override
  Future<void> submitReport({
    required String date,
    required String tasks,
    required String decisions,
    required String notes,
  }) async {
    submitted = {'tasks': tasks, 'decisions': decisions, 'notes': notes};
  }
}

void submitRulesTests() {
  group('Daily report submit rules', () {
    test('Key tasks is required', () {
      final useCase = SubmitDailyReportUseCase(_RecordingReportRepository());
      expect(
        () => useCase(date: '2026-11-28', tasks: '   '),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.reportTasksRequired)),
      );
    });

    test('Key decisions and Notes are optional (can be empty)', () async {
      final repo = _RecordingReportRepository();
      await SubmitDailyReportUseCase(repo)(date: '2026-11-28', tasks: ' Built the login ');

      expect(repo.submitted, {'tasks': 'Built the login', 'decisions': '', 'notes': ''});
    });
  });
}
