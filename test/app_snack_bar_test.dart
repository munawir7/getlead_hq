import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/widgets/app_snack_bar.dart';

void main() {
  Future<void> pumpAndShow(WidgetTester tester, {required bool atTop}) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Task details')),
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => AppSnackBar.show(context, 'Updated', atTop: atTop),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('atTop shows the message under the app bar, then closes', (tester) async {
    await pumpAndShow(tester, atTop: true);

    expect(find.text('Updated'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(tester.getTopLeft(find.text('Updated')).dy, lessThan(150));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Updated'), findsNothing);
  });

  testWidgets('a second top message replaces the first', (tester) async {
    await pumpAndShow(tester, atTop: true);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('Updated'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('default is still the bottom SnackBar', (tester) async {
    await pumpAndShow(tester, atTop: false);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(tester.getTopLeft(find.text('Updated')).dy, greaterThan(500));
  });

  testWidgets('top card: title, detail line, closes with the X', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Task details')),
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => AppSnackBar.show(
                  context,
                  'Status changed to Active',
                  title: 'Task updated',
                  atTop: true,
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('Task updated'), findsOneWidget);
    expect(find.text('Status changed to Active'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Task updated'), findsNothing);
  });
}
