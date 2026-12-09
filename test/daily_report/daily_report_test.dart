import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/features/daily_report/data/datasources/daily_report_remote_datasource.dart';
import 'package:getlead_hq/features/daily_report/data/models/daily_report_model.dart';
import 'package:getlead_hq/features/daily_report/data/repositories/daily_report_repository_impl.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/report_answers.dart';
import 'package:getlead_hq/features/daily_report/domain/report_forms.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/submit_daily_report_usecase.dart';

/// A fake server: records each request and answers with [reply]
/// (or fails with [status] when it is 400 or more).
(Dio, List<RequestOptions>) _server(Object? Function(RequestOptions) reply, {int status = 200}) {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        final response = Response(
          requestOptions: options,
          data: reply(options),
          statusCode: status,
        );
        if (status >= 400) {
          handler.reject(
            DioException.badResponse(
              statusCode: status,
              requestOptions: options,
              response: response,
            ),
          );
        } else {
          handler.resolve(response);
        }
      },
    ),
  );
  return (dio, requests);
}

Map<String, dynamic> _row(String date, {String tasks = 't', String? submittedAt}) => {
  'id': 1,
  'date': date,
  'name': 'Test User',
  'role': 'developer',
  'report_data': '{"tasks":"$tasks","decisions":"","notes":""}',
  'submitted_at': submittedAt ?? '$date 17:30:00',
  'time': '05:30 PM',
};

void main() {
  submitRulesTests();

  group('DailyReportModel', () {
    test('decodes report_data sent as a JSON string', () {
      final model = DailyReportModel.fromJson({
        'id': 7,
        'name': 'Test User',
        'role': 'dev',
        'report_data': '{"tasks":"Built login","decisions":"Use Provider","notes":"-"}',
        'time': '5:30 PM',
      }, date: '2026-11-24');

      expect(model.data, {'tasks': 'Built login', 'decisions': 'Use Provider', 'notes': '-'});
      expect(model.reportDate, DateTime(2026, 11, 24));
    });

    test('broken report_data gives empty fields instead of crashing', () {
      final model = DailyReportModel.fromJson({
        'id': 1,
        'name': 'A',
        'report_data': '{not json',
      }, date: '2026-11-24');
      expect(model.data, isEmpty);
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

  group('GET /reports/my', () {
    test('Recent Reports: one call with days, newest first', () async {
      final (dio, requests) = _server(
        (_) => {
          'ok': true,
          'reports': [_row('2026-11-30'), _row('2026-12-02'), _row('2026-12-01')],
        },
      );
      final repo = DailyReportRepositoryImpl(DailyReportRemoteDatasource(dio));

      final reports = await repo.getMyRecentReports(days: 7);

      expect(requests.single.path, '/reports/my');
      expect(requests.single.queryParameters, {'days': 7});
      expect(reports.map((r) => r.date), ['2026-12-02', '2026-12-01', '2026-11-30']);
    });

    test('a date: asks for that day only', () async {
      final (dio, requests) = _server(
        (_) => {
          'reports': [_row('2026-11-04', tasks: 'mine')],
        },
      );
      final repo = DailyReportRepositoryImpl(DailyReportRemoteDatasource(dio));

      final report = await repo.getMyReport('2026-11-04');

      expect(requests.single.queryParameters, {'date': '2026-11-04'});
      expect(report?.data['tasks'], 'mine');
    });

    test('no report that day: null', () async {
      final (dio, _) = _server((_) => {'reports': []});
      final repo = DailyReportRepositoryImpl(DailyReportRemoteDatasource(dio));

      expect(await repo.getMyReport('2026-11-04'), isNull);
    });

    test('days stays within 1–90 (the server limit)', () async {
      final (dio, requests) = _server((_) => {'reports': []});
      final datasource = DailyReportRemoteDatasource(dio);

      await datasource.getMyReports(days: 365);
      await datasource.getMyReports(days: 0);

      expect(requests.map((r) => r.queryParameters['days']), [90, 1]);
    });

    test('reads the list from "reports", "data" or a plain list', () async {
      for (final body in [
        {
          'reports': [_row('2026-12-01')],
        },
        {
          'data': [_row('2026-12-01')],
        },
        [_row('2026-12-01')],
      ]) {
        final (dio, _) = _server((_) => body);
        expect(await DailyReportRemoteDatasource(dio).getMyReports(days: 7), hasLength(1));
      }
    });

    test('the date comes from the row, or from submitted_at', () {
      final withDate = DailyReportModel.fromJson(_row('2026-12-01'));
      final noDate = DailyReportModel.fromJson({
        ..._row('x'),
        'date': null,
        'submitted_at': '2026-11-28 17:05:58',
      });

      expect(withDate.date, '2026-12-01');
      expect(noDate.date, '2026-11-28');
    });

    test('the real /reports/my reply: object report_data, time from submitted_at', () async {
      // Same shape as the live reply (3 Dec 2026), with placeholder text.
      final (dio, _) = _server(
        (_) => {
          'ok': true,
          'from': '2026-11-27',
          'to': '2026-12-03',
          'summary': {'days': 7, 'submitted': 2, 'missed': 5},
          'calendar': [
            {'date': '2026-12-02', 'day': 'Wed', 'submitted': true},
          ],
          'reports': [
            {
              'id': 2714,
              'date': '2026-12-02',
              'day': 'Wed',
              'report_data': {
                'tasks': 'Task text',
                'decisions': 'Decision text',
                'notes': 'Note text',
              },
              'submitted_at': '2026-12-02 09:46:54',
              'updated_at': '2026-12-02 17:57:05',
            },
            {
              'id': 2706,
              'date': '2026-12-01',
              'day': 'Tue',
              'report_data': {'tasks': 'Older', 'decisions': '', 'notes': ''},
              'submitted_at': '2026-12-01 17:58:10',
              'updated_at': '2026-12-01 17:58:10',
            },
          ],
        },
      );
      final repo = DailyReportRepositoryImpl(DailyReportRemoteDatasource(dio));

      final reports = await repo.getMyRecentReports(days: 7);

      expect(reports.map((r) => r.date), ['2026-12-02', '2026-12-01']);
      final latest = reports.first;
      expect(latest.data, {
        'tasks': 'Task text',
        'decisions': 'Decision text',
        'notes': 'Note text',
      });
      expect(formatReportTime(latest.time), '09:46 AM');
      expect(formatReportTime(reports.last.time), '05:58 PM');
    });

    test('a server error becomes a readable message', () async {
      final (dio, _) = _server(
        (_) => {'ok': false, 'error': 'Days must be between 1 and 90'},
        status: 422,
      );
      final repo = DailyReportRepositoryImpl(DailyReportRemoteDatasource(dio));

      expect(
        repo.getMyRecentReports(days: 7),
        throwsA(
          isA<AppException>().having((e) => e.message, 'message', 'Days must be between 1 and 90'),
        ),
      );
    });
  });
}

class _RecordingReportRepository implements DailyReportRepository {
  Map<String, dynamic>? submitted;

  @override
  Future<DailyReportEntity?> getMyReport(String date) async => null;

  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async => [];

  @override
  Future<void> submitReport({required String date, required Map<String, dynamic> data}) async {
    submitted = data;
  }
}

void submitRulesTests() {
  group('Daily report questions by role', () {
    test('each web role has its own questions; others get the general form', () {
      expect(ReportForms.forRole('sales_rep').first.key, 'calls_made');
      expect(ReportForms.forRole('HR').first.key, 'attendance');
      expect(ReportForms.forRole('junior_flutter_developer').map((s) => s.key), [
        'tasks',
        'decisions',
        'notes',
      ]);
      expect(ReportForms.forRole('').map((s) => s.key), ['tasks', 'decisions', 'notes']);
    });

    test('a saved report is shown with the form its keys belong to', () {
      expect(ReportForms.forReport({'calls_made': 5}).first.key, 'calls_made');
      expect(
        ReportForms.forReport({'tasks': 'x'}, role: 'developer').map((s) => s.key),
        contains('bugs_fixed'),
      );
    });
  });

  group('Daily report submit rules', () {
    test('general form: every answer optional, text trimmed and always sent', () async {
      final repo = _RecordingReportRepository();
      await SubmitDailyReportUseCase(repo)(
        date: '2026-11-28',
        steps: ReportForms.forRole(''),
        values: {'tasks': ' Built the login '},
      );

      expect(repo.submitted, {'tasks': 'Built the login', 'decisions': '', 'notes': ''});
    });

    test('sales: numbers sent as numbers under the web keys, empty ones left out', () async {
      final repo = _RecordingReportRepository();
      await SubmitDailyReportUseCase(repo)(
        date: '2026-11-28',
        steps: ReportForms.forRole('sales_rep'),
        values: {
          'calls_made': '12',
          'calls_connected': '',
          'demos_scheduled': '3',
          'payments_amount': '1500.50',
          'notes': ' none ',
        },
      );

      expect(repo.submitted, {
        'calls_made': 12,
        'demos_scheduled': 3,
        'payments_amount': 1500.5,
        'hot_leads': '',
        'notes': 'none',
      });
    });

    test('secretary: payments are a list of the filled rows', () async {
      final repo = _RecordingReportRepository();
      await SubmitDailyReportUseCase(repo)(
        date: '2026-11-28',
        steps: ReportForms.forRole('secretary'),
        values: {'tickets_handled': '4'},
        rows: {
          'payments': [
            {'customer': 'Acme', 'amount': '2000', 'type': 'renewal'},
            {'customer': '', 'amount': '', 'type': 'new'}, // untouched row
          ],
        },
      );

      expect(repo.submitted, {
        'payments': [
          {'customer': 'Acme', 'amount': 2000, 'type': 'renewal'},
        ],
        'tickets_handled': 4,
        'notes': '',
      });
    });
  });

  group('Daily report answers in the read-only view', () {
    test('pairs show each label; lists show one line per row', () {
      final sales = ReportForms.forRole('sales_rep');
      final demos = sales.firstWhere((s) => s.key == 'demos');
      expect(
        ReportAnswers.answerText(demos, {'demos_scheduled': 3, 'demos_completed': 2.0}),
        'Scheduled: 3\nCompleted: 2',
      );

      final payments = ReportForms.forRole('secretary').first;
      expect(
        ReportAnswers.answerText(payments, {
          'payments': [
            {'customer': 'Acme', 'amount': 2000, 'type': 'renewal'},
          ],
        }),
        'Acme  ·  ₹ 2000  ·  Renewal',
      );
      expect(ReportAnswers.answerText(demos, const {}), isEmpty);
    });
  });
}
