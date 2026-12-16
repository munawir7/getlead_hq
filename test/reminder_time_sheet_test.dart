import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/reminder_time_sheet.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';

/// Opens the sheet from a button; [result] gets what it returns.
Future<List<ReminderTime?>> _open(WidgetTester tester, ReminderTime initial) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final result = <ReminderTime?>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result.add(await ReminderTimeSheet.show(context, initial)),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('a quick pick and Save return that time', (tester) async {
    final result = await _open(tester, ReminderTime.defaultTime);
    expect(find.text('5:30 PM'), findsWidgets); // preview + quick pick

    await tester.tap(find.widgetWithText(ChoiceChip, '6:00 PM'));
    await tester.pumpAndSettle();
    expect(find.text('6:00 PM'), findsWidgets);

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(result, [const ReminderTime(18, 0)]);
  });

  testWidgets('Cancel returns nothing (the old time is kept)', (tester) async {
    final result = await _open(tester, ReminderTime.defaultTime);
    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(result, [null]);
  });

  testWidgets('the wheel runs from 12:00 PM to 6:30 PM and uses 5-minute steps', (tester) async {
    await _open(tester, const ReminderTime(16, 43));

    final wheel = tester.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
    expect(wheel.minimumDate!.hour, 12);
    expect(wheel.minimumDate!.minute, 0);
    expect(wheel.maximumDate!.hour, 18);
    expect(wheel.maximumDate!.minute, 30);
    expect(wheel.minuteInterval, 5);
    // An older odd minute is rounded down onto the wheel.
    expect(find.text('4:40 PM'), findsOneWidget);
  });

  testWidgets('turning the wheel to AM never gives a morning time', (tester) async {
    final result = await _open(tester, ReminderTime.defaultTime);
    await tester.drag(find.text('PM'), const Offset(0, 60));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(result.single!.isAllowed, isTrue);
  });
}
