import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/staff/presentation/pages/apply_leave_page.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_dashboard_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_charts.dart';

import 'staff_test_helpers.dart';

void main() {
  test('chart year dropdowns offer at least 5 years, newest first', () {
    final years = StaffTestProviders().dashboard.availableYears;
    final thisYear = DateTime.now().year;

    expect(years.length, greaterThanOrEqualTo(StaffDashboardProvider.minYearsShown));
    expect(years.first, thisYear);
    expect(years.take(5), [for (var y = thisYear; y > thisYear - 5; y--) y]);
    expect(
      years.last,
      lessThanOrEqualTo(StaffDashboardProvider.firstYear),
    ); // 2025 data stays reachable
  });

  setUp(() => FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User'}));

  group('StaffDashboardProvider', () {
    test('loads the number cards from attendance and leave', () async {
      final p = StaffTestProviders();
      await p.dashboard.load();

      expect(p.dashboard.hasLoaded, isTrue);
      expect(p.dashboard.summary, isNotNull);
      expect(p.dashboard.leaveTotal, 29); // 12 annual + 5 sick + 12 casual
      expect(p.dashboard.pendingRequests, 0);
      expect(p.dashboard.monthlyPresent, hasLength(12));
      expect(p.dashboard.monthlyLeave, hasLength(12));
    });

    test('a new leave request shows up as pending after refresh', () async {
      final p = StaffTestProviders();
      await p.leave.load();
      await p.leave.applyLeave(
        leaveType: 'casual',
        fromDate: DateTime(2026, 12, 1),
        toDate: DateTime(2026, 12, 1),
        reason: 'Personal work',
      );

      await p.dashboard.load();
      expect(p.dashboard.pendingRequests, 1);
    });

    test('changing the attendance year loads that year', () async {
      final p = StaffTestProviders();
      await p.dashboard.load();
      final lastYear = DateTime.now().year - 1;

      await p.dashboard.setAttendanceYear(lastYear);

      expect(p.dashboard.attendanceYear, lastYear);
      expect(p.dashboard.isLoadingAttendanceYear, isFalse);
      // A full past year of weekdays has present days in every month.
      expect(p.dashboard.monthlyPresent.every((d) => d > 0), isTrue);
    });

    test('working hours cannot move into a future month', () async {
      final p = StaffTestProviders();
      await p.dashboard.load();
      final current = p.dashboard.hoursMonth;

      await p.dashboard.changeHoursMonth(1);
      expect(p.dashboard.hoursMonth, current);

      await p.dashboard.changeHoursMonth(-1);
      expect(p.dashboard.canGoNextHoursMonth, isTrue);
      expect(p.dashboard.dailyHours.values.every((h) => h == 9), isTrue);
    });
  });

  testWidgets('every Staff section fits with a 130% font and long name', (tester) async {
    await pumpStaffPage(
      tester,
      textScale: 1.3,
      name: 'Muhammed Abdul Rahman Kunjimoideen',
      role: 'senior_customer_success_and_onboarding_manager',
    );
    for (final tab in [
      AppStrings.attendance,
      AppStrings.leave,
      AppStrings.profile,
      AppStrings.dashboard,
    ]) {
      await tapStaffTab(tester, tab);
    }
    expect(find.text(AppStrings.quickActions), findsOneWidget);
  });

  group('Dashboard screen on a small phone', () {
    testWidgets('renders cards, quick actions and all three charts', (tester) async {
      await pumpStaffPage(tester);

      // "Days Present" is both a card label and the chart axis name.
      expect(find.text(AppStrings.daysPresent), findsNWidgets(2));
      expect(find.text(AppStrings.leaveBalance), findsOneWidget);
      expect(find.text(AppStrings.pendingRequests), findsOneWidget);
      expect(find.text(AppStrings.markAttendance), findsOneWidget);
      expect(find.byType(WorkingHoursChart), findsOneWidget);
      expect(find.byType(MonthlyAttendanceChart), findsOneWidget);
      expect(find.byType(MonthlyLeaveChart), findsOneWidget);
    });

    testWidgets('Mark Attendance opens the Attendance section', (tester) async {
      await pumpStaffPage(tester);

      final button = find.text(AppStrings.markAttendance);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.todaysAttendance), findsOneWidget);
    });

    testWidgets('View Attendance opens Attendance, Apply for Leave opens the form', (tester) async {
      await pumpStaffPage(tester);

      final reports = find.text(AppStrings.viewAttendance);
      await tester.ensureVisible(reports);
      await tester.pumpAndSettle();
      await tester.tap(reports);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.todaysAttendance), findsOneWidget);

      await tapStaffTab(tester, AppStrings.dashboard);
      final apply = find.text(AppStrings.applyForLeave);
      await tester.ensureVisible(apply);
      await tester.pumpAndSettle();
      await tester.tap(apply);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyLeavePage), findsOneWidget);
    });

    testWidgets('quick action labels are never cut off (360 dp, 130% text)', (tester) async {
      await pumpStaffPage(tester, textScale: 1.3);

      for (final label in [AppStrings.applyForLeave, AppStrings.viewAttendance]) {
        final text = find.text(label);
        await tester.ensureVisible(text);
        await tester.pumpAndSettle();
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(paragraph.didExceedMaxLines, isFalse, reason: '"$label" is cut off');
      }
    });
  });
}
