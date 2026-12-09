import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';

void main() {
  testWidgets('✕ shows only okawith text and clears everything in one tap', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppSearchField(onChanged: changes.add)),
      ),
    );

    final clear = find.byTooltip(AppStrings.clearSearch);
    expect(clear, findsNothing);

    await tester.enterText(find.byType(TextField), 'quarterly report');
    await tester.pump();
    expect(clear, findsOneWidget);

    await tester.tap(clear);
    await tester.pump();

    expect(find.text('quarterly report'), findsNothing);
    expect(changes.last, ''); // the list goes back to unfiltered
    expect(clear, findsNothing);
  });

  testWidgets('starts with the search still applied (after switching tabs)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppSearchField(initialValue: 'invoice', onChanged: (_) {}),
        ),
      ),
    );
    expect(find.text('invoice'), findsOneWidget);
    expect(find.byTooltip(AppStrings.clearSearch), findsOneWidget);
  });
}
