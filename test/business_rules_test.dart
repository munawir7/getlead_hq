import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_summary.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/daily_report/domain/report_dates.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_summary_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/leave_dates.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';

/// The business rules live in the domain layer, so they are tested here
/// without any screen.

class _TasksRepo implements TasksRepository {
  Map<String, dynamic>? created;
  Map<String, dynamic>? updated;
  String? comment;

  @override
  Future<void> createTask(Map<String, dynamic> data) async => created = data;

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async => updated = data;

  @override
  Future<void> addComment(int id, String comment) async => this.comment = comment;

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [];

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => throw UnimplementedError();
}

class _LoginRepo implements LoginRepository {
  String? mobile;

  @override
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  }) async {
    this.mobile = mobile;
    throw const AppException('stop here');
  }

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> logout() async {}
}

TaskEntity _task({DateTime? due, TaskStatus status = TaskStatus.pending}) => TaskEntity(
  id: 1,
  title: 'Test task',
  description: null,
  priority: 'normal',
  status: status,
  dueDate: due,
  category: 'other',
  assigneeName: 'Test User',
  creatorName: 'Test User',
  createdAt: DateTime(2026, 12, 1),
);

AssetEntity _asset(int id, AssetStatus status, {DateTime? warrantyUntil}) => AssetEntity(
  id: id,
  tag: 'AST-$id',
  name: 'TEST ASSET',
  type: 'laptop',
  status: status,
  warrantyUntil: warrantyUntil,
);

void main() {
  group('Tasks', () {
    test('create: title is required, spaces only do not count', () {
      final repo = _TasksRepo();
      expect(
        () => CreateTaskUseCase(repo)(title: '   ', priority: 'normal', category: 'other'),
        throwsA(
          isA<AppException>().having((e) => e.message, 'message', AppStrings.taskTitleRequired),
        ),
      );
      expect(repo.created, isNull);
    });

    test('create: what is sent to the API', () async {
      final repo = _TasksRepo();
      await CreateTaskUseCase(repo)(
        title: '  Call client  ',
        description: '   ',
        priority: 'high',
        category: 'sales',
        dueDate: DateTime(2026, 12, 9, 15, 30),
      );
      expect(repo.created, {
        'title': 'Call client',
        'description': null,
        'assigned_to': null,
        'priority': 'high',
        'due_date': '2026-12-09',
        'category': 'sales',
        'project_id': null,
      });
    });

    test('update: only the changed fields, status as its API value', () async {
      final repo = _TasksRepo();
      await UpdateTaskUsecase(repo)(1, status: TaskStatus.inProgress);
      expect(repo.updated, {'status': 'in_progress'});
      await UpdateTaskUsecase(repo)(1, priority: 'urgent');
      expect(repo.updated, {'priority': 'urgent'});
    });

    test('comment: trimmed, and empty text cannot be posted', () async {
      final repo = _TasksRepo();
      expect(AddCommentUseCase.canPost('   '), isFalse);
      expect(AddCommentUseCase.canPost(' ok '), isTrue);
      await AddCommentUseCase(repo)(1, '  Done  ');
      expect(repo.comment, 'Done');
    });

    test('due today / overdue', () {
      final now = DateTime(2026, 12, 9, 10);
      expect(_task(due: DateTime(2026, 12, 9)).isDueToday(now), isTrue);
      expect(_task(due: DateTime(2026, 12, 9), status: TaskStatus.done).isDueToday(now), isFalse);
      expect(_task(due: DateTime(2026, 12, 10)).isDueToday(now), isFalse);
      expect(_task().isDueToday(now), isFalse);
    });
  });

  group('Login', () {
    test('a wrong mobile or PIN is refused before any request', () async {
      final repo = _LoginRepo();
      expect(
        () => LoginUseCase(repo)(mobile: '123', pin: '1234'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.mobileInvalid)),
      );
      expect(
        () => LoginUseCase(repo)(mobile: '9876543210', pin: '12'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.pinInvalid)),
      );
      expect(repo.mobile, isNull);
    });

    test('spaces around the mobile number are removed', () async {
      final repo = _LoginRepo();
      await expectLater(
        LoginUseCase(repo)(mobile: ' 9876543210 ', pin: '1234'),
        throwsA(isA<AppException>()),
      );
      expect(repo.mobile, '9876543210');
    });
  });

  group('Assets', () {
    test('needs care: in repair, maintenance or warranty expired', () {
      final today = DateTime(2026, 12, 9);
      expect(_asset(1, AssetStatus.inRepair).needsCare(today), isTrue);
      expect(_asset(2, AssetStatus.maintenance).needsCare(today), isTrue);
      expect(
        _asset(3, AssetStatus.active, warrantyUntil: DateTime(2026, 12, 8)).needsCare(today),
        isTrue,
      );
      expect(
        _asset(4, AssetStatus.active, warrantyUntil: DateTime(2026, 12, 9)).needsCare(today),
        isFalse,
      );
    });

    test('summary counts', () {
      final summary = AssetSummary.of([
        _asset(1, AssetStatus.active),
        _asset(2, AssetStatus.active),
        _asset(3, AssetStatus.inRepair),
      ], DateTime(2026, 12, 9));
      expect(summary.total, 3);
      expect(summary.active, 2);
      expect(summary.needsCare, 1);
    });
  });

  group('Dates', () {
    final now = DateTime(2026, 12, 9, 18, 40);

    test('daily report: last 7 days (today + 6 before), today selected', () {
      expect(ReportDates.earliest(now), DateTime(2026, 12, 3));
      expect(ReportDates.latest(now), DateTime(2026, 12, 9));
      expect(ReportDates.initial(now), DateTime(2026, 12, 9));
    });

    test('daily report window: edges in, older and future days out', () {
      expect(ReportDates.isAllowed(DateTime(2026, 12, 9, 23, 59), now), isTrue);
      expect(ReportDates.isAllowed(DateTime(2026, 12, 3), now), isTrue);
      expect(ReportDates.isAllowed(DateTime(2026, 12, 2), now), isFalse);
      expect(ReportDates.isAllowed(DateTime(2026, 12, 10), now), isFalse);
      expect(ReportDates.isAllowed(DateTime(2025, 6), now), isFalse);
    });

    test('daily report window crosses a month and a year', () {
      final jan2 = DateTime(2027, 1, 2, 9);
      expect(ReportDates.earliest(jan2), DateTime(2026, 12, 27));
      expect(ReportDates.isAllowed(DateTime(2026, 12, 27), jan2), isTrue);
      expect(ReportDates.isAllowed(DateTime(2026, 12, 26), jan2), isFalse);
    });

    test('leave: 30 days back, one year ahead, "to" cleared when before "from"', () {
      expect(LeaveDates.earliestFrom(now), DateTime(2026, 11, 9));
      expect(LeaveDates.latest(now), DateTime(2027, 12, 9));
      final from = DateTime(2026, 12, 10);
      expect(LeaveDates.keepToDate(DateTime(2026, 12, 8), from), isNull);
      expect(LeaveDates.keepToDate(DateTime(2026, 12, 12), from), DateTime(2026, 12, 12));
      expect(LeaveDates.keepToDate(null, from), isNull);
    });
  });

  group('Leave and attendance totals', () {
    test('leave used / allowed over all types', () {
      const balances = [
        LeaveBalanceEntity(type: 'casual', label: 'Casual', used: 2, total: 12),
        LeaveBalanceEntity(type: 'sick', label: 'Sick', used: 1, total: 6),
      ];
      expect(balances.totalUsed, 3);
      expect(balances.totalAllowance, 18);
    });

    test('hours per day: only days with both times', () {
      final month = AttendanceMonth(
        year: 2026,
        month: 12,
        records: [
          AttendanceRecordEntity(
            date: DateTime(2026, 12, 1),
            checkIn: DateTime(2026, 12, 1, 9),
            checkOut: DateTime(2026, 12, 1, 17, 30),
            status: AttendanceStatus.present,
          ),
          AttendanceRecordEntity(
            date: DateTime(2026, 12, 2),
            checkIn: DateTime(2026, 12, 2, 9),
            checkOut: null,
            status: AttendanceStatus.present,
          ),
        ],
        summary: const AttendanceSummaryEntity(
          workingDays: 2,
          present: 2,
          absent: 0,
          totalWorked: Duration(hours: 8, minutes: 30),
        ),
      );
      expect(month.hoursByDay, {1: 8.5});
    });
  });
}
