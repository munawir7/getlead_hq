import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/widgets/app_pin_input.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:provider/provider.dart';

/// Refuses every login (wrong number or PIN), or accepts it when
/// [acceptAs] is given.
class _FakeRepository implements LoginRepository {
  final String? acceptAs;

  _FakeRepository({this.acceptAs});

  @override
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  }) async {
    final name = acceptAs;
    if (name == null) throw const AppException(AppStrings.invalidCredentials);
    return LoginEntity(
      token: 't',
      staff: StaffEntity(id: 1, name: name, role: 'staff'),
    );
  }

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> logout() async {}
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> pumpLogin(WidgetTester tester, {String? acceptAs}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final repo = _FakeRepository(acceptAs: acceptAs);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider(create: (_) => RecentMobileStorage(const FlutterSecureStorage())),
          ChangeNotifierProvider(
            create: (_) =>
                LoginProvider(LoginUseCase(repo), CheckSessionUseCase(repo), LogoutUseCase(repo)),
          ),
        ],
        child: MaterialApp(
          home: const LoginPage(),
          routes: {AppRoutes.home: (_) => const Scaffold(body: Text('Home'))},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder mobileField() => find.byType(TextFormField).first;

  Future<void> enterPin(WidgetTester tester, String pin) async {
    final boxes = find.descendant(of: find.byType(AppPinInput), matching: find.byType(TextField));
    for (var i = 0; i < pin.length; i++) {
      await tester.enterText(boxes.at(i), pin[i]);
      await tester.pump();
    }
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.ensureVisible(find.text(AppStrings.signIn));
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
  }

  testWidgets('wrong number or PIN shows a "Sign in failed" popup', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(mobileField(), '9000000001');
    await enterPin(tester, '1234');
    await signIn(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(AppStrings.loginFailedTitle), findsOneWidget);
    expect(find.text(AppStrings.invalidCredentials), findsOneWidget);
  });

  testWidgets('after OK the message is gone and does not come back', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(mobileField(), '9000000001');
    await enterPin(tester, '1234');
    await signIn(tester);

    await tester.tap(find.text(AppStrings.ok));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(AppStrings.invalidCredentials), findsNothing);

    // The number is kept so the user can correct it; the PIN is cleared.
    expect(find.text('9000000001'), findsOneWidget);
  });

  testWidgets('no errors while typing before the first Sign In', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(mobileField(), '90');
    await tester.pump();
    expect(find.text(AppStrings.mobileInvalid), findsNothing);
  });

  testWidgets('after Sign In, field errors update live while typing', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(mobileField(), '90');
    await signIn(tester);
    expect(find.text(AppStrings.mobileInvalid), findsOneWidget);
    expect(find.text(AppStrings.pinRequired), findsOneWidget);

    await tester.enterText(mobileField(), '9000000001');
    await tester.pump();
    expect(find.text(AppStrings.mobileInvalid), findsNothing);

    await enterPin(tester, '12');
    expect(find.text(AppStrings.pinRequired), findsNothing);
    expect(find.text(AppStrings.pinInvalid), findsOneWidget);

    await enterPin(tester, '1234');
    expect(find.text(AppStrings.pinInvalid), findsNothing);
  });

  testWidgets('successful sign in opens home with a welcome message', (tester) async {
    await pumpLogin(tester, acceptAs: 'Test User');
    await tester.enterText(mobileField(), '9000000001');
    await enterPin(tester, '1234');
    await tester.ensureVisible(find.text(AppStrings.signIn));
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text(AppStrings.loginSuccessTitle), findsOneWidget);
    expect(find.text('Welcome back, Test.'), findsOneWidget);

    // Closes by itself after a few seconds.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.loginSuccessTitle), findsNothing);
  });

  test('welcome text falls back when the name is missing', () {
    expect(AppStrings.welcomeBack(''), 'Welcome to Getlead HQ.');
    expect(AppStrings.welcomeBack('Test'), 'Welcome back, Test.');
  });
}
