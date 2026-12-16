import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/network/connectivity_provider.dart';
import 'package:getlead_hq/core/security/secure_screen.dart';
import 'package:getlead_hq/core/widgets/app_offline_banner.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_daily_report.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/reminder_time_sheet.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/report_reminder_button.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';
import 'package:getlead_hq/features/reminders/domain/reminder_settings_repository.dart';
import 'package:getlead_hq/features/reminders/domain/report_reminder_scheduler.dart';
import 'package:getlead_hq/features/reminders/domain/usecases/sync_report_reminder_usecase.dart';
import 'package:getlead_hq/features/reminders/presentation/report_reminder_controller.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:provider/provider.dart';

// ---------- Daily report reminder ----------

class _Scheduler implements ReportReminderScheduler {
  DateTime? scheduledAt;
  bool? beforeCutoff;
  int cancels = 0;

  @override
  Future<void> schedule(DateTime at, {required bool beforeCutoff}) async {
    scheduledAt = at;
    this.beforeCutoff = beforeCutoff;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    scheduledAt = null;
  }

  @override
  Future<bool> wasLaunchedByReminder() async => false;
}

class _Settings implements ReminderSettingsRepository {
  ReminderTime? saved;

  @override
  Future<ReminderTime> readTime() async => saved ?? ReminderTime.defaultTime;

  @override
  Future<void> saveTime(ReminderTime time) async => saved = time;
}

class _Attendance implements AttendanceRepository {
  TodayAttendanceEntity today;
  _Attendance(this.today);

  @override
  Future<TodayAttendanceEntity> getToday() async => today;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reports implements DailyReportRepository {
  final Map<String, DailyReportEntity> byDate = {};
  bool fails = false;

  @override
  Future<DailyReportEntity?> getMyReport(String date) async {
    if (fails) throw Exception('offline');
    return byDate[date];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _day = DateTime(2026, 12, 2);

TodayAttendanceEntity _today({DateTime? checkIn, AttendanceStatus? status}) =>
    TodayAttendanceEntity(date: _day, checkIn: checkIn, checkOut: null, status: status);

const _report = DailyReportEntity(
  id: 1,
  date: '2026-12-02',
  name: 'Test User',
  role: 'developer',
  data: {'tasks': 'x', 'decisions': '', 'notes': ''},
  time: '05:00 PM',
);

({SyncReportReminderUseCase sync, _Scheduler scheduler, _Reports reports, _Settings settings})
_reminder(TodayAttendanceEntity today, {DateTime? now, ReminderTime? time}) {
  final scheduler = _Scheduler();
  final reports = _Reports();
  final settings = _Settings()..saved = time;
  final sync = SyncReportReminderUseCase(
    GetTodayAttendanceUseCase(_Attendance(today)),
    GetMyDailyReportUseCase(reports),
    scheduler,
    settings,
    now: () => now ?? DateTime(2026, 12, 2, 10),
  );
  return (sync: sync, scheduler: scheduler, reports: reports, settings: settings);
}

void main() {
  group('daily report reminder', () {
    test('checked in, no report yet: reminder at the default 5:30 PM', () async {
      final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9, 30)));
      expect(await r.sync(), ReminderState.scheduled);
      expect(r.scheduler.scheduledAt, DateTime(2026, 12, 2, 17, 30));
      expect(r.scheduler.beforeCutoff, isTrue); // mentions the 6:30 PM cutoff
    });

    test('the staff member\'s own time is used', () async {
      final r = _reminder(
        _today(checkIn: DateTime(2026, 12, 2, 9)),
        time: const ReminderTime(16, 45),
      );
      expect(await r.sync(), ReminderState.scheduled);
      expect(r.scheduler.scheduledAt, DateTime(2026, 12, 2, 16, 45));
      expect(r.scheduler.beforeCutoff, isTrue);
    });

    test('at exactly 6:30 PM the portal is closing: no cutoff line', () async {
      final r = _reminder(
        _today(checkIn: DateTime(2026, 12, 2, 9)),
        time: ReminderTime.portalCutoff,
      );
      expect(await r.sync(), ReminderState.scheduled);
      expect(r.scheduler.scheduledAt, DateTime(2026, 12, 2, 18, 30));
      expect(r.scheduler.beforeCutoff, isFalse);
    });

    test('marked present by HR (no check-in time) also counts', () async {
      final r = _reminder(_today(status: AttendanceStatus.present));
      expect(await r.sync(), ReminderState.scheduled);
    });

    test('not checked in or on leave: no reminder', () async {
      expect(await _reminder(_today()).sync(), ReminderState.notCheckedIn);
      final leave = _reminder(_today(status: AttendanceStatus.leave));
      expect(await leave.sync(), ReminderState.notCheckedIn);
      expect(leave.scheduler.scheduledAt, isNull);
    });

    test('report already submitted: the reminder is removed', () async {
      final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9)));
      await r.sync();
      r.reports.byDate['2026-12-02'] = _report;
      expect(await r.sync(), ReminderState.reportDone);
      expect(r.scheduler.scheduledAt, isNull);
    });

    test('after the reminder time nothing is scheduled', () async {
      final r = _reminder(
        _today(checkIn: DateTime(2026, 12, 2, 9)),
        now: DateTime(2026, 12, 2, 17, 31),
      );
      expect(await r.sync(), ReminderState.tooLate);
      expect(r.scheduler.scheduledAt, isNull);
    });

    test('the notice says the portal closes at 6:30 PM', () {
      expect(
        AppStrings.reportReminderBody,
        contains('The portal will not accept submissions after 6:30 PM.'),
      );
    });

    test('the controller never throws (e.g. offline) and cancels at session end', () async {
      final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9)));
      r.reports.fails = true;
      final controller = ReportReminderController(r.sync, r.scheduler, r.settings);
      expect(await controller.sync(), isNull);
      await controller.cancel();
      expect(r.scheduler.cancels, 1);
    });
  });

  group('reminder time', () {
    test('allowed from 12:00 PM to 6:30 PM, not a minute outside', () {
      expect(const ReminderTime(18, 30).isAllowed, isTrue);
      expect(const ReminderTime(12, 0).isAllowed, isTrue);
      expect(const ReminderTime(11, 59).isAllowed, isFalse);
      expect(const ReminderTime(0, 0).isAllowed, isFalse);
      expect(const ReminderTime(18, 31).isAllowed, isFalse);
      expect(const ReminderTime(23, 0).isAllowed, isFalse);
    });

    test('a time after 6:30 PM is refused and the old one is kept', () async {
      final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9)));
      final controller = ReportReminderController(r.sync, r.scheduler, r.settings);

      expect(await controller.setTime(const ReminderTime(19, 0)), isFalse);
      expect(r.settings.saved, isNull);
      expect(await controller.readTime(), ReminderTime.defaultTime);
    });

    test('default 5:30 PM; only times before 6:30 PM mention the cutoff', () {
      expect(ReminderTime.defaultTime, const ReminderTime(17, 30));
      expect(const ReminderTime(18, 29).isBeforeCutoff, isTrue);
      expect(const ReminderTime(18, 30).isBeforeCutoff, isFalse);
      expect(const ReminderTime(8, 0).isBeforeCutoff, isTrue);
    });

    test('saved as "HH:mm"; anything unreadable falls back to 5:30 PM', () {
      expect(const ReminderTime(9, 5).toStorage(), '09:05');
      expect(ReminderTime.fromStorage('16:40'), const ReminderTime(16, 40));
      // Unreadable, or after 6:30 PM (for example saved by an older version).
      for (final bad in [null, '', '25:00', '10:61', 'ten:30', '1030', '19:45', '09:00']) {
        expect(ReminderTime.fromStorage(bad), ReminderTime.defaultTime, reason: '$bad');
      }
    });

    test('changing the time saves it and moves today\'s reminder', () async {
      final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9)));
      final controller = ReportReminderController(r.sync, r.scheduler, r.settings);
      expect(await controller.readTime(), ReminderTime.defaultTime);

      expect(await controller.setTime(const ReminderTime(16, 0)), isTrue);

      expect(await controller.readTime(), const ReminderTime(16, 0));
      expect(r.scheduler.scheduledAt, DateTime(2026, 12, 2, 16));
    });
  });

  testWidgets('Top bar bell opens the reminder picker; cancelling keeps the time', (tester) async {
    final r = _reminder(_today(checkIn: DateTime(2026, 12, 2, 9)));
    final controller = ReportReminderController(r.sync, r.scheduler, r.settings);
    await tester.pumpWidget(
      Provider.value(
        value: controller,
        child: const MaterialApp(home: Scaffold(body: ReportReminderButton())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip(AppStrings.reminderTooltip('5:30 PM')), findsOneWidget);

    await tester.tap(find.byType(ReportReminderButton));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderTimeSheet), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byTooltip(AppStrings.reminderTooltip('5:30 PM')), findsOneWidget);
    expect(r.settings.saved, isNull); // nothing changed
  });

  group('offline banner', () {
    testWidgets('shows while offline, then "Back online" for a moment', (tester) async {
      final changes = StreamController<bool>();
      addTearDown(changes.close);
      final connectivity = ConnectivityProvider(changes: changes.stream, check: () async => true);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: connectivity,
          child: const MaterialApp(
            home: AppOfflineBanner(child: Scaffold(body: Text('Page'))),
          ),
        ),
      );
      expect(find.text(AppStrings.offlineBanner), findsNothing);

      changes.add(false);
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.offlineBanner), findsOneWidget);
      expect(find.text('Page'), findsOneWidget); // last data stays on screen

      changes.add(true);
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.offlineBanner), findsNothing);
      expect(find.text(AppStrings.backOnline), findsOneWidget);

      await tester.pump(AppOfflineBanner.backOnlineDuration + const Duration(milliseconds: 100));
      expect(find.text(AppStrings.backOnline), findsNothing);
    });

    test('a failing connectivity check counts as online', () async {
      final c = ConnectivityProvider(
        changes: Stream<bool>.error(Exception('no plugin')),
        check: () async => throw Exception('no plugin'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(c.isOnline, isTrue);
    });
  });

  group('screenshot blocking', () {
    testWidgets('on while a PIN screen is open, off when the last one closes', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('getlead_hq/secure_screen'),
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('getlead_hq/secure_screen'),
          null,
        ),
      );

      // A secure page with a secure popup on top.
      await tester.pumpWidget(
        const MaterialApp(
          home: SecureScreen(child: SecureScreen(child: Text('PIN'))),
        ),
      );
      expect(calls, ['enable']);
      expect(SecureScreen.openCount, 2);

      await tester.pumpWidget(const MaterialApp(home: Text('Home')));
      expect(calls, ['enable', 'disable']);
      expect(SecureScreen.openCount, 0);
    });
  });
}
