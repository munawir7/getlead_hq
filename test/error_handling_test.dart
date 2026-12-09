import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/features/auth/data/models/login_model.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:getlead_hq/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:getlead_hq/features/tasks/data/models/task_detail_model.dart';

DioException _error(int status, [Object? body]) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

Dio _replying(Object? body) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
      },
    ),
  );
  return dio;
}

Map<String, dynamic> _taskRow(Object? id) => {
  'id': id,
  'title': 'Task $id',
  'status': 'pending',
  'created_at': '2026-11-01 10:00:00',
};

/// Check-in is accepted, but reading today again fails.
class _MarkedNotReloadedRepo implements AttendanceRepository {
  @override
  Future<TodayAttendanceEntity> checkIn() async => throw const AttendanceMarkedNotReloaded();

  @override
  Future<TodayAttendanceEntity> checkOut() async => throw const AttendanceMarkedNotReloaded();

  // Anything else (the quiet month refresh) fails like a dropped connection.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(const AppException(AppStrings.noInternet));
}

void main() {
  group('reading API replies safely', () {
    test('numbers arrive as numbers or text', () {
      expect(jsonInt(17), 17);
      expect(jsonInt('17'), 17);
      expect(jsonInt(17.0), 17);
      expect(jsonInt('abc'), isNull);
      expect(jsonInt(null), isNull);
    });

    test('one broken task is skipped, not the whole list', () async {
      final dio = _replying({
        'tasks': [_taskRow(1), _taskRow('2'), _taskRow('not a number'), 'junk', null],
      });

      final tasks = await TasksRemoteDatasource(dio).getTasks();

      expect(tasks.map((t) => t.id), [1, 2]);
    });

    test('a reply without a task list gives no tasks instead of a crash', () async {
      expect(await TasksRemoteDatasource(_replying('<html>…</html>')).getTasks(), isEmpty);
    });

    test('one odd comment or history row does not hide the task', () {
      final detail = TaskDetailModel.fromJson({
        'task': _taskRow(5),
        'comments': [
          {
            'id': '1',
            'staff_name': 'Test User',
            'comment': 'ok',
            'created_at': '2026-11-02 10:00:00',
          },
          'junk',
        ],
        'history': [
          {'id': 2, 'staff_name': null, 'action': null, 'created_at': '2026-11-02 10:00:00'},
        ],
      });

      expect(detail.task.id, 5);
      expect(detail.comments.single.comment, 'ok');
      expect(detail.history.single.staffName, '');
    });

    test('login: an id as text or a missing role is not a failed login', () {
      final login = LoginModel.fromJson({
        'token': ' abc ',
        'staff': {'id': '7', 'name': 'Test User', 'role': null},
      });

      expect(login.token, 'abc');
      expect(login.staff.id, 7);
      expect(login.staff.role, '');
    });

    test('login: no token is never a login', () {
      expect(
        safeApiCall(
          () async => LoginModel.fromJson({
            'staff': {'id': 1},
          }),
        ),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('clear messages when the server gives no reason', () {
    test('403, 404, 408, 422 and 429', () {
      expect(mapDioException(_error(403)).message, AppStrings.noPermission);
      expect(mapDioException(_error(404, '<html>Not found</html>')).message, AppStrings.notFound);
      expect(mapDioException(_error(408)).message, AppStrings.timeout);
      expect(mapDioException(_error(422, {'errors': {}})).message, AppStrings.checkDetails);
      expect(mapDioException(_error(429)).message, AppStrings.tooManyRequests);
    });

    test("the server's own short reason still wins", () {
      expect(mapDioException(_error(404, {'error': 'Task not found'})).message, 'Task not found');
    });
  });

  group('check in accepted but the reload failed', () {
    test('counts as checked in, showing the time it was marked', () async {
      final repo = _MarkedNotReloadedRepo();
      final provider = AttendanceProvider(
        GetTodayAttendanceUseCase(repo),
        GetAttendanceMonthUseCase(repo),
        CheckInUseCase(repo),
        CheckOutUseCase(repo),
      );

      final before = DateTime.now();
      expect(await provider.checkIn(), isTrue);
      expect(provider.actionError, isNull);
      expect(provider.today?.checkIn, isNotNull);
      expect(
        provider.today!.checkIn!.isBefore(before.subtract(const Duration(seconds: 1))),
        isFalse,
      );

      // Check out works the same way and keeps the check-in time.
      final checkedIn = provider.today!.checkIn;
      expect(await provider.checkOut(), isTrue);
      expect(provider.today?.checkIn, checkedIn);
      expect(provider.today?.checkOut, isNotNull);
    });
  });
}
