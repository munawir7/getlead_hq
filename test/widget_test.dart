import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/main.dart';

/// App start smoke tests: the splash screen routes to the right page
/// depending on whether a login token is saved on the phone.
void main() {
  testWidgets('opens the login page when no session is saved', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.signIn), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });

  testWidgets('opens Home directly when a session is saved', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'test-token',
      'staff_name': 'Test User',
      'staff_role': 'junior_flutter_developer',
    });

    await tester.pumpWidget(const MyApp());
    // Let the splash route; the network calls fail fast in tests.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text(AppStrings.signIn), findsNothing);
    expect(find.text('TU'), findsOneWidget); // initials in the top bar (Test User)
  });
}
