import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/staff/domain/entities/attendance_record_entity.dart';
import 'package:getlead_hq/features/staff/domain/entities/today_attendance_entity.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/attendance_widgets.dart';

void main() {
  final date = DateTime(2026, 11, 30);

  Future<void> pump(WidgetTester tester, TodayAttendanceEntity today) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayAttendanceCard(
            today: today,
            isMarking: false,
            onCheckIn: () {},
            onCheckOut: () {},
          ),
        ),
      ),
    );
  }

  test('marked by HR without a time: no check in', () {
    final today = TodayAttendanceEntity(
      date: date,
      checkIn: null,
      checkOut: null,
      status: AttendanceStatus.present,
    );
    expect(today.isMarkedWithoutCheckIn, isTrue);
    expect(today.canCheckIn, isFalse);

    final notMarked = TodayAttendanceEntity(date: date, checkIn: null, checkOut: null);
    expect(notMarked.canCheckIn, isTrue);
  });

  testWidgets('"Marked present today" replaces the buttons', (tester) async {
    await pump(
      tester,
      TodayAttendanceEntity(
        date: date,
        checkIn: null,
        checkOut: null,
        status: AttendanceStatus.present,
      ),
    );

    expect(find.text(AppStrings.markedPresentToday), findsOneWidget);
    expect(find.text(AppStrings.markedByHr), findsOneWidget);
    expect(find.text(AppStrings.checkIn), findsNothing);
    expect(find.text(AppStrings.checkOut), findsNothing);
  });

  testWidgets('half day and leave have their own text', (tester) async {
    await pump(
      tester,
      TodayAttendanceEntity(
        date: date,
        checkIn: null,
        checkOut: null,
        status: AttendanceStatus.halfDay,
      ),
    );
    expect(find.text(AppStrings.markedHalfDayToday), findsOneWidget);

    await pump(
      tester,
      TodayAttendanceEntity(
        date: date,
        checkIn: null,
        checkOut: null,
        status: AttendanceStatus.leave,
      ),
    );
    expect(find.text(AppStrings.onLeaveToday), findsOneWidget);
  });

  testWidgets('not marked yet: Check In / Check Out buttons as before', (tester) async {
    await pump(tester, TodayAttendanceEntity(date: date, checkIn: null, checkOut: null));

    expect(find.text(AppStrings.checkIn), findsOneWidget);
    expect(find.text(AppStrings.checkOut), findsOneWidget);
    expect(find.text(AppStrings.markedPresentToday), findsNothing);
  });

  testWidgets('checked in with a time: buttons and the time, not the panel', (tester) async {
    await pump(
      tester,
      TodayAttendanceEntity(
        date: date,
        checkIn: DateTime(2026, 11, 30, 9, 30),
        checkOut: null,
        status: AttendanceStatus.present,
      ),
    );

    expect(find.text(AppStrings.checkOut), findsOneWidget);
    expect(find.textContaining(AppStrings.checkedInAt), findsOneWidget);
    expect(find.text(AppStrings.markedPresentToday), findsNothing);
  });
}
