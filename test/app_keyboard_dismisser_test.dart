import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/widgets/app_keyboard_dismisser.dart';

void main() {
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<void> pump(WidgetTester tester, {VoidCallback? onButton}) {
    return tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => AppKeyboardDismisser(child: child!),
        home: Scaffold(
          body: Column(
            children: [
              TextField(key: const Key('field'), focusNode: focus),
              ElevatedButton(onPressed: onButton ?? () {}, child: const Text('Button')),
              const Expanded(
                child: SizedBox(key: Key('empty'), width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool keyboardOpen(WidgetTester tester) => focus.hasFocus;

  testWidgets('tapping empty space closes the keyboard', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    expect(keyboardOpen(tester), isTrue);

    await tester.tap(find.byKey(const Key('empty')));
    await tester.pump();
    expect(keyboardOpen(tester), isFalse);
  });

  testWidgets('tapping the field again keeps the keyboard open', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    expect(keyboardOpen(tester), isTrue);
  });

  testWidgets('buttons still work and handle the tap themselves', (tester) async {
    var pressed = 0;
    await pump(tester, onButton: () => pressed++);
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    await tester.tap(find.text('Button'));
    await tester.pump();
    expect(pressed, 1);
  });
}
