import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_balance_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/apply_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/cancel_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/change_pin_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_leave_overview_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_my_profile_usecase.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';

import 'staff_test_helpers.dart';

const _storage = TokenStorage(FlutterSecureStorage());

({StaffProfileProvider profile, LeaveProvider leave}) _providers() {
  final repository = StaffRepositoryImpl(StaffSampleDatasource(_storage));
  return (
    profile: StaffProfileProvider(GetMyProfileUseCase(repository), ChangePinUseCase(repository)),
    leave: LeaveProvider(
      GetLeaveOverviewUseCase(repository),
      ApplyLeaveUseCase(repository),
      CancelLeaveUseCase(repository),
    ),
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'staff_name': 'Test User',
      'staff_role': 'junior_flutter_developer',
    });
  });

  group('leaveDaysBetween', () {
    test('counts both ends and ignores time of day', () {
      expect(leaveDaysBetween(DateTime(2026, 12, 1, 18), DateTime(2026, 12, 1, 9)), 1);
      expect(leaveDaysBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 3)), 3);
    });
  });

  group('ApplyLeaveUseCase rules', () {
    final useCase = ApplyLeaveUseCase(StaffRepositoryImpl(StaffSampleDatasource(_storage)));
    const balance = LeaveBalanceEntity(type: 'sick', label: 'Sick Leave', used: 4, total: 5);

    test('the reason is optional', () async {
      await expectLater(
        useCase(
          leaveType: 'sick',
          fromDate: DateTime(2026, 12, 1),
          toDate: DateTime(2026, 12, 1),
          reason: '  ',
        ),
        completes,
      );
    });

    test('rejects to date before from date', () {
      expect(
        () => useCase(
          leaveType: 'sick',
          fromDate: DateTime(2026, 12, 3),
          toDate: DateTime(2026, 12, 1),
          reason: 'Flu',
        ),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.toBeforeFrom)),
      );
    });

    test('rejects more days than the remaining balance', () {
      expect(
        () => useCase(
          leaveType: 'sick',
          fromDate: DateTime(2026, 12, 1),
          toDate: DateTime(2026, 12, 2),
          reason: 'Flu',
          balance: balance,
        ),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('LeaveProvider', () {
    test('a new request appears as pending and can be filtered', () async {
      final leave = _providers().leave;
      await leave.load();

      final ok = await leave.applyLeave(
        leaveType: 'casual',
        fromDate: DateTime(2026, 12, 1),
        toDate: DateTime(2026, 12, 2),
        reason: 'Family function',
      );

      expect(ok, isTrue);
      expect(leave.requests.single.status, LeaveStatus.pending);

      leave.setStatusFilter(LeaveStatus.approved);
      expect(leave.requests, isEmpty);

      leave.setStatusFilter(null);
      leave.search('family');
      expect(leave.requests, hasLength(1));
    });

    test('paging works like the web table (Show 10, Previous / Next)', () async {
      final leave = _providers().leave;
      await leave.load();
      for (var day = 1; day <= 12; day++) {
        await leave.applyLeave(
          leaveType: 'casual',
          fromDate: DateTime(2026, 12, day),
          toDate: DateTime(2026, 12, day),
          reason: 'Request $day',
        );
      }

      // Show 10: first page has 10, "Showing 1 to 10 of 12 entries".
      expect(leave.pageSize, 10);
      expect(leave.pageRequests, hasLength(10));
      expect((leave.firstEntry, leave.lastEntry), (1, 10));
      expect(leave.hasPreviousPage, isFalse);
      expect(leave.hasNextPage, isTrue);

      leave.nextPage();
      expect(leave.pageRequests, hasLength(2));
      expect((leave.firstEntry, leave.lastEntry), (11, 12));
      expect(leave.hasNextPage, isFalse);

      // A bigger page size starts again at page 1 and fits everything.
      leave.setPageSize(25);
      expect(leave.page, 1);
      expect(leave.pageRequests, hasLength(12));
      expect(leave.hasNextPage, isFalse);

      // Searching also starts again at page 1.
      leave
        ..setPageSize(10)
        ..nextPage()
        ..search('Request 1');
      expect(leave.page, 1);
    });

    test('shows the rule message when the request is invalid', () async {
      final leave = _providers().leave;
      await leave.load();

      final ok = await leave.applyLeave(
        leaveType: 'sick',
        fromDate: DateTime(2026, 12, 1),
        toDate: DateTime(2026, 12, 10),
        reason: 'Flu',
      );

      expect(ok, isFalse);
      expect(leave.actionError, contains('5 days'));
    });
  });

  group('StaffPage renders on a small phone without overflow', () {
    testWidgets('Profile section', (tester) async {
      await pumpStaffPage(tester);
      await tapStaffTab(tester, AppStrings.profile);

      expect(find.text('Test User'), findsWidgets);
      expect(find.text('Junior flutter developer'), findsOneWidget);
      expect(find.text(AppStrings.contactInformation), findsOneWidget);
    });

    testWidgets('Leave section', (tester) async {
      await pumpStaffPage(tester);
      await tapStaffTab(tester, AppStrings.leave);

      expect(find.text(AppStrings.leaveManagement), findsOneWidget);
      expect(find.text('Annual Leave'), findsOneWidget);
      // Empty table texts, like the web.
      final empty = find.text(AppStrings.noLeaveRequests);
      // The page has two scrollables (page + tab row); scroll the page.
      await tester.scrollUntilVisible(empty, 300, scrollable: find.byType(Scrollable).first);
      expect(empty, findsOneWidget);
      expect(find.text(AppStrings.showingEntries(0, 0, 0)), findsOneWidget);
      expect(find.text(AppStrings.show), findsOneWidget);
    });
  });
}
