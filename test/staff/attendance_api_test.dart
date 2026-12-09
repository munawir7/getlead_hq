import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/data/datasources/attendance_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/models/attendance_month_model.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';

Map<String, dynamic> _reply(int month, {int present = 23, List<Map<String, dynamic>>? records}) => {
  'ok': true,
  'month': month,
  'year': 2026,
  'month_label': 'October 2026',
  'summary': {
    'working_days': 22,
    'present': present,
    'half_day': 1,
    'on_leave': 0,
    'absent': 0,
    'late_days': 0,
    'total_hours': 0,
  },
  'records':
      records ??
      [
        {
          'date': '2026-10-31',
          'day': 'Sat',
          'status': 'present',
          'check_in': null,
          'check_out': null,
          'late_minutes': 0,
          'hours': null,
          'remarks': null,
        },
        {
          'date': '2026-10-12',
          'day': 'Mon',
          'status': 'half_day',
          'check_in': null,
          'check_out': null,
          'late_minutes': 0,
          'hours': null,
          'remarks': 'LATE ARRIVAL',
        },
      ],
};

/// Answers `/attendance/my` from [byMonth] and records every request.
(Dio, List<RequestOptions>) _dio(Map<int, Map<String, dynamic>> byMonth) {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        final month = options.queryParameters['month'] as int;
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: byMonth[month] ?? _reply(month, present: 0, records: []),
          ),
        );
      },
    ),
  );
  return (dio, requests);
}

void main() {
  group('AttendanceMonthModel', () {
    final month = AttendanceMonthModel.fromJson(_reply(10));

    test('summary tiles: working 22, present 23, absent 0, 0h', () {
      expect(month.summary.workingDays, 22);
      expect(month.summary.present, 23);
      expect(month.summary.absent, 0);
      expect(month.summary.totalWorked, Duration.zero);
    });

    test('records: date, status, remarks; no times yet', () {
      final halfDay = month.records.last;
      expect(halfDay.date, DateTime(2026, 10, 12));
      expect(halfDay.status, AttendanceStatus.halfDay);
      expect(halfDay.remarks, 'LATE ARRIVAL');
      expect(halfDay.checkIn, isNull);
      expect(month.records.first.remarks, isNull);
    });

    test('check in / out times are read when the server sends them', () {
      final m = AttendanceMonthModel.fromJson(
        _reply(
          10,
          records: [
            {
              'date': '2026-10-05',
              'status': 'present',
              'check_in': '09:32:00',
              'check_out': '18:05',
              'remarks': '',
            },
          ],
        ),
      );
      final r = m.records.single;
      expect(r.checkIn, DateTime(2026, 10, 5, 9, 32));
      expect(r.checkOut, DateTime(2026, 10, 5, 18, 5));
      expect(r.worked, const Duration(hours: 8, minutes: 33));
      expect(r.remarks, isNull);
    });

    test('other statuses and total hours', () {
      final m = AttendanceMonthModel.fromJson({
        'summary': {'total_hours': 7.5},
        'records': [
          {'date': '2026-10-02', 'status': 'absent'},
          {'date': '2026-10-03', 'status': 'on_leave'},
        ],
      });
      expect(m.summary.totalWorked, const Duration(hours: 7, minutes: 30));
      expect(m.records.map((r) => r.status), [AttendanceStatus.absent, AttendanceStatus.leave]);
    });
  });

  group('AttendanceApiDatasource', () {
    final now = DateTime(2026, 11, 30, 10);

    test('asks /attendance/my with month and year', () async {
      final (dio, requests) = _dio({10: _reply(10)});
      final ds = AttendanceApiDatasource(dio, now: () => now);

      final records = await ds.getMonthRecords(year: 2026, month: 10);
      final summary = await ds.getMonthSummary(year: 2026, month: 10);

      expect(records.length, 2);
      expect(summary.present, 23);
      expect(requests.length, 1, reason: 'records and summary share one request');
      expect(requests.single.path, '/attendance/my');
      expect(requests.single.queryParameters, {'month': 10, 'year': 2026});
    });

    test("today comes from this month's records", () async {
      final (dio, _) = _dio({
        11: _reply(
          11,
          records: [
            {'date': '2026-11-30', 'status': 'present', 'check_in': '09:30', 'check_out': null},
          ],
        ),
      });
      final today = await AttendanceApiDatasource(dio, now: () => now).getToday();

      expect(today.date, DateTime(2026, 11, 30));
      expect(today.checkIn, DateTime(2026, 11, 30, 9, 30));
      expect(today.checkOut, isNull);
    });

    test('yearly chart: one request per month so far, future months 0', () async {
      final (dio, requests) = _dio({10: _reply(10), 11: _reply(11, present: 18)});
      final days = await AttendanceApiDatasource(dio, now: () => now).getYearlyPresentDays(2026);

      expect(days.length, 12);
      expect(days[9], 23); // October
      expect(days[10], 18); // November
      expect(days[11], 0); // December: future, not asked
      expect(requests.length, 11);
    });

    test('check in: POST, then today is read again', () async {
      var checkedIn = false;
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            if (options.method == 'POST') {
              checkedIn = true;
              handler.resolve(
                Response(requestOptions: options, statusCode: 200, data: {'ok': true}),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: _reply(
                  11,
                  records: [
                    {
                      'date': '2026-11-30',
                      'status': 'present',
                      'check_in': checkedIn ? '09:30' : null,
                    },
                  ],
                ),
              ),
            );
          },
        ),
      );
      final ds = AttendanceApiDatasource(dio, now: () => now);

      expect((await ds.getToday()).checkIn, isNull);
      final today = await ds.checkIn();

      expect(requests.where((r) => r.method == 'POST').single.path, '/attendance/check-in');
      expect(today.checkIn, DateTime(2026, 11, 30, 9, 30), reason: 'fresh, not the cached month');
    });

    test('check out: the times come from the reply, no second request', () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'ok': true,
                  'message': 'Checked out successfully',
                  'date': '2026-11-30',
                  'check_in': '09:35',
                  'check_out': '16:49',
                  'hours': 7.25,
                },
              ),
            );
          },
        ),
      );

      final today = await AttendanceApiDatasource(dio, now: () => now).checkOut();

      expect(requests.single.path, '/attendance/check-out');
      expect(today.date, DateTime(2026, 11, 30));
      expect(today.checkIn, DateTime(2026, 11, 30, 9, 35));
      expect(today.checkOut, DateTime(2026, 11, 30, 16, 49));
      expect(today.isComplete, isTrue);
    });

    test('check in: the time comes from the reply, check out still open', () {
      final today = AttendanceMonthModel.todayFromMarkReply({
        'ok': true,
        'message': 'Checked in successfully',
        'date': '2026-11-30',
        'check_in': '17:22',
        'late_minutes': 472,
      })!;

      expect(today.checkIn, DateTime(2026, 11, 30, 17, 22));
      expect(today.checkOut, isNull);
      expect(today.canCheckOut, isTrue);
      expect(today.canCheckIn, isFalse);
    });

    test('a reply without times is read again from /attendance/my', () {
      expect(AttendanceMonthModel.todayFromMarkReply({'ok': true}), isNull);
      expect(
        AttendanceMonthModel.todayFromMarkReply({'date': '2026-11-30', 'check_in': null}),
        isNull,
      );
      expect(AttendanceMonthModel.todayFromMarkReply('<html>'), isNull);
    });

    for (final (name, path, error) in [
      ('check in', '/attendance/check-in', 'Attendance already marked as present for today'),
      ('check out', '/attendance/check-out', 'You have not checked in today'),
    ]) {
      test('$name refused: the server reason is shown', () async {
        final requests = <RequestOptions>[];
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              final response = Response(
                requestOptions: options,
                statusCode: 200,
                data: {'ok': false, 'error': error},
              );
              // Like the app interceptor: {"ok": false} becomes an error.
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: response,
                  type: DioExceptionType.badResponse,
                ),
              );
            },
          ),
        );
        final ds = AttendanceApiDatasource(dio, now: () => now);

        await expectLater(
          name == 'check in' ? ds.checkIn() : ds.checkOut(),
          throwsA(isA<AppException>().having((e) => e.message, 'message', error)),
        );
        expect(requests.single.method, 'POST');
        expect(requests.single.path, path);
      });
    }
  });
}
