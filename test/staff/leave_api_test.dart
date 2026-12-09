import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/models/my_leaves_model.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';

/// Shape of the real replies (1 Dec).
const _leave = {
  'id': 156,
  'leave_type': 'Casual Leave',
  'from_date': '2026-12-02',
  'to_date': '2026-12-05',
  'days': 4,
  'reason': 'family function',
  'status': 'pending',
  'approved_at': null,
  'applied_at': '2026-12-01 09:48',
};

Map<String, dynamic> _myLeaves({List<Map<String, dynamic>> leaves = const []}) => {
  'ok': true,
  'year': 2025,
  'balances': [
    {'leave_type': 'Annual Leave', 'total': 12, 'used': 0, 'remaining': 12},
    {'leave_type': 'Sick Leave', 'total': 5, 'used': 1, 'remaining': 4},
    {'leave_type': 'Casual Leave', 'total': 12, 'used': 0, 'remaining': 12},
  ],
  'leaves': leaves,
  'total': leaves.length,
};

(Dio, List<RequestOptions>) _dio(Object? Function(RequestOptions) reply) {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        final body = reply(options);
        if (body is Map && body['ok'] == false) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 422, data: body),
              type: DioExceptionType.badResponse,
            ),
          );
          return;
        }
        handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
      },
    ),
  );
  return (dio, requests);
}

void main() {
  final fallback = StaffSampleDatasource(const TokenStorage(FlutterSecureStorage()));

  group('MyLeavesModel', () {
    test('balances: Annual 12, Sick 4 of 5 left, Casual 12', () {
      final m = MyLeavesModel.fromJson(_myLeaves());
      expect(m.balances.map((b) => b.label), ['Annual Leave', 'Sick Leave', 'Casual Leave']);
      expect(m.balances[1].used, 1);
      expect(m.balances[1].total, 5);
      expect(m.balances[1].remaining, 4);
      expect(m.balances.first.type, 'Annual Leave', reason: 'the name is the key sent back');
      expect(m.requests, isEmpty);
    });

    test('a leave row', () {
      final r = MyLeavesModel.fromJson(_myLeaves(leaves: [_leave])).requests.single;
      expect(r.id, 156);
      expect(r.leaveType, 'Casual Leave');
      expect(r.fromDate, DateTime(2026, 12, 2));
      expect(r.toDate, DateTime(2026, 12, 5));
      expect(r.days, 4);
      expect(r.reason, 'family function');
      expect(r.status, LeaveStatus.pending);
    });

    test('approved / rejected, newest first, broken dates skipped', () {
      final m = MyLeavesModel.fromJson(
        _myLeaves(
          leaves: [
            {
              ..._leave,
              'id': 1,
              'from_date': '2026-03-01',
              'to_date': '2026-03-01',
              'status': 'approved',
            },
            {..._leave, 'id': 2, 'status': 'rejected'},
            {..._leave, 'id': 3, 'from_date': 'soon'},
          ],
        ),
      );
      expect(m.requests.map((r) => r.id), [2, 1]);
      expect(m.requests.map((r) => r.status), [LeaveStatus.rejected, LeaveStatus.approved]);
    });
  });

  group('StaffApiDatasource leave', () {
    test('balances and requests share one GET /leaves/my', () async {
      final (dio, requests) = _dio((_) => _myLeaves(leaves: [_leave]));
      final ds = StaffApiDatasource(dio, fallback: fallback, now: () => DateTime(2026, 12, 1));

      final results = await Future.wait([ds.getLeaveBalances(), ds.getLeaveRequests()]);

      expect((results[0] as List).length, 3);
      expect((results[1] as List).length, 1);
      expect(requests.length, 1);
      expect(requests.single.path, '/leaves/my');
      // Without the year the server answers for 2025 (no leaves).
      expect(requests.single.queryParameters, {'year': 2026});
    });

    test('apply: POST /leaves with leave_type, dates and reason', () async {
      final (dio, requests) = _dio(
        (_) => {'ok': true, 'message': 'Leave request submitted', 'leave': _leave},
      );

      await StaffApiDatasource(dio, fallback: fallback).applyLeave(
        leaveType: 'Casual Leave',
        fromDate: DateTime(2026, 12, 2),
        toDate: DateTime(2026, 12, 5),
        reason: 'family function',
      );

      final post = requests.single;
      expect(post.method, 'POST');
      expect(post.path, '/leaves');
      expect(post.data, {
        'leave_type': 'Casual Leave',
        'from_date': '2026-12-02',
        'to_date': '2026-12-05',
        'reason': 'family function',
      });
    });

    test('apply without a reason: sent as an empty reason', () async {
      final (dio, requests) = _dio(
        (_) => {'ok': true, 'message': 'Leave request submitted', 'leave': _leave},
      );

      await StaffApiDatasource(dio, fallback: fallback).applyLeave(
        leaveType: 'Casual Leave',
        fromDate: DateTime(2026, 12, 7),
        toDate: DateTime(2026, 12, 7),
        reason: '',
      );

      expect((requests.single.data as Map)['reason'], '');
    });

    test('apply refused: the server reason is shown', () async {
      final (dio, _) = _dio(
        (_) => {'ok': false, 'error': 'Leave dates overlap an existing request'},
      );

      await expectLater(
        StaffApiDatasource(dio, fallback: fallback).applyLeave(
          leaveType: 'Casual Leave',
          fromDate: DateTime(2026, 12, 2),
          toDate: DateTime(2026, 12, 5),
          reason: 'x',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            'Leave dates overlap an existing request',
          ),
        ),
      );
    });

    test('the dashboard chart asks for the year it shows', () async {
      final (dio, requests) = _dio((_) => _myLeaves());
      await StaffApiDatasource(
        dio,
        fallback: fallback,
        now: () => DateTime(2026, 12, 1),
      ).getYearlyLeaveDays(2025);
      expect(requests.single.queryParameters, {'year': 2025});
    });

    test(
      'yearly leave chart: days per month, rejected not counted, month-crossing split',
      () async {
        final (dio, _) = _dio(
          (_) => _myLeaves(
            leaves: [
              {
                ..._leave,
                'id': 1,
                'from_date': '2026-03-30',
                'to_date': '2026-04-02',
                'status': 'approved',
              },
              {
                ..._leave,
                'id': 2,
                'from_date': '2026-12-02',
                'to_date': '2026-12-05',
                'status': 'pending',
              },
              {
                ..._leave,
                'id': 3,
                'from_date': '2026-06-01',
                'to_date': '2026-06-10',
                'status': 'rejected',
              },
              {
                ..._leave,
                'id': 4,
                'from_date': '2025-12-30',
                'to_date': '2026-01-01',
                'status': 'approved',
              },
            ],
          ),
        );

        final days = await StaffApiDatasource(dio, fallback: fallback).getYearlyLeaveDays(2026);

        expect(days[0], 1); // 1 Jan (the 2025 part is another year)
        expect(days[2], 2); // 30–31 Mar
        expect(days[3], 2); // 1–2 Apr
        expect(days[5], 0); // June leave was rejected
        expect(days[11], 4); // 2–5 Dec, pending
      },
    );
  });
}
