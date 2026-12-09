import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/features/staff/data/datasources/attendance_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/attendance_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:intl/intl.dart';

import 'staff_test_helpers.dart';

AttendanceProvider _attendance() {
  final repository = AttendanceRepositoryImpl(AttendanceSampleDatasource());
  return AttendanceProvider(
    GetTodayAttendanceUseCase(repository),
    GetAttendanceMonthUseCase(repository),
    CheckInUseCase(repository),
    CheckOutUseCase(repository),
  );
}

void main() {
  group('Check in / out rules', () {
    final repository = AttendanceRepositoryImpl(AttendanceSampleDatasource());
    final today = DateTime(2026, 11, 28);

    test('cannot check in twice', () {
      final state = TodayAttendanceEntity(date: today, checkIn: today, checkOut: null);
      expect(
        () => CheckInUseCase(repository)(state),
        throwsA(
          isA<AppException>().having((e) => e.message, 'message', AppStrings.alreadyCheckedIn),
        ),
      );
    });

    test('cannot check out before checking in', () {
      final state = TodayAttendanceEntity(date: today, checkIn: null, checkOut: null);
      expect(
        () => CheckOutUseCase(repository)(state),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.checkInFirst)),
      );
    });

    test('cannot check out twice', () {
      final state = TodayAttendanceEntity(date: today, checkIn: today, checkOut: today);
      expect(
        () => CheckOutUseCase(repository)(state),
        throwsA(
          isA<AppException>().having((e) => e.message, 'message', AppStrings.alreadyCheckedOut),
        ),
      );
    });
  });

  group('Sample datasource', () {
    test('a past month has only weekday records and a matching summary', () async {
      final ds = AttendanceSampleDatasource(now: () => DateTime(2026, 11, 28, 10));
      final records = await ds.getMonthRecords(year: 2026, month: 10);
      final summary = await ds.getMonthSummary(year: 2026, month: 10);

      expect(records.every((r) => r.date.weekday <= DateTime.friday), isTrue);
      expect(summary.workingDays, 22); // weekdays in October 2026
      expect(summary.present + summary.absent, records.length);
    });
  });

  group('AttendanceProvider', () {
    test('check in then check out updates today and the month', () async {
      final provider = _attendance();
      await provider.load();
      expect(provider.today!.canCheckIn, isTrue);

      expect(await provider.checkIn(), isTrue);
      expect(provider.today!.canCheckOut, isTrue);
      expect(provider.statusByDay[DateTime.now().day], AttendanceStatus.present);

      expect(await provider.checkOut(), isTrue);
      expect(provider.today!.isComplete, isTrue);

      // A third action is blocked by the rules, with a clear message.
      expect(await provider.checkOut(), isFalse);
      expect(provider.actionError, AppStrings.alreadyCheckedOut);
    });

    test('History has its own month and year, separate from the calendar', () async {
      final provider = _attendance();
      await provider.load();
      final now = DateTime.now();

      // Starts on the current month, like the calendar.
      expect(provider.historyMonth, DateTime(now.year, now.month));
      expect(provider.historyRecords.length, provider.records.length);

      // A month in last year has records; the calendar does not move.
      await provider.setHistoryYear(now.year - 1);
      await provider.setHistoryMonth(3);
      expect(provider.historyMonth, DateTime(now.year - 1, 3));
      expect(provider.historyRecords, isNotEmpty);
      expect(provider.selectedMonth, DateTime(now.year, now.month));

      // A future month is allowed and simply has no records (like the web).
      await provider.setHistoryYear(now.year);
      await provider.setHistoryMonth(12);
      if (now.month < 12) expect(provider.historyRecords, isEmpty);

      expect(provider.historyYears, [2023, 2024, 2025, 2026, 2027]);
    });

    test('cannot browse into a future month', () async {
      final provider = _attendance();
      await provider.load();
      final current = provider.selectedMonth;

      expect(provider.canGoNext, isFalse);
      await provider.changeMonth(1);
      expect(provider.selectedMonth, current);

      await provider.changeMonth(-1);
      expect(provider.selectedMonth, DateTime(current.year, current.month - 1));
      expect(provider.canGoNext, isTrue);
    });
  });

  testWidgets('Attendance section renders on a small phone without overflow', (tester) async {
    await pumpStaffPage(tester);
    await tapStaffTab(tester, AppStrings.attendance);

    expect(find.text(AppStrings.todaysAttendance), findsOneWidget);

    // History shows its own Month and Year dropdowns (current month first).
    final now = DateTime.now();
    final monthName = DateFormat('MMMM').format(now);
    await tester.scrollUntilVisible(find.text(monthName), 300);
    expect(find.text(monthName), findsOneWidget);
    expect(find.text('${now.year}'), findsOneWidget);
    await tester.scrollUntilVisible(find.text(AppStrings.todaysAttendance), -300);
    expect(find.text(AppStrings.checkIn), findsOneWidget);
    expect(find.text(AppStrings.workingDays), findsOneWidget);

    await tester.tap(find.text(AppStrings.checkIn));
    await tester.pumpAndSettle();
    expect(find.textContaining(AppStrings.checkedInAt), findsOneWidget);
  });
}
