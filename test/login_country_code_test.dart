import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/utils/validators.dart';
import 'package:getlead_hq/core/widgets/app_pin_input.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/features/auth/presentation/widgets/country_picker_sheet.dart';
import 'package:provider/provider.dart';

/// Accepts every login and remembers what was sent.
class _RecordingRepository implements LoginRepository {
  CountryCode? country;
  String? mobile;

  @override
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  }) async {
    this.country = country;
    this.mobile = mobile;
    return LoginEntity(
      token: 't',
      staff: const StaffEntity(id: 1, name: 'Test User', role: 'staff'),
    );
  }

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> logout() async {}
}

const _uae = CountryCode(
  isoCode: 'AE',
  name: 'United Arab Emirates',
  flag: '🇦🇪',
  dialCode: '971',
  minLength: 9,
  maxLength: 9,
);

void main() {
  group('Validators.mobile by country', () {
    test('India needs exactly 10 digits (the default)', () {
      expect(Validators.mobile('9000000001'), isNull);
      expect(Validators.mobile('900000001'), AppStrings.mobileInvalid);
    });

    test('UAE needs 9 digits', () {
      final uae = CountryCodes.find(isoCode: 'AE');
      expect(Validators.mobile('500000001', country: uae), isNull);
      expect(Validators.mobile('5000000012', country: uae), 'Enter a valid 9-digit mobile number');
    });

    test('a range is shown when a country allows two lengths', () {
      final my = CountryCodes.find(isoCode: 'MY');
      expect(Validators.mobile('123456789', country: my), isNull);
      expect(Validators.mobile('1234567890', country: my), isNull);
      expect(
        Validators.mobile('12345678', country: my),
        'Enter a valid 9 to 10 digit mobile number',
      );
    });
  });

  test('countries are found by name, ISO code or dialling code', () {
    expect(_uae.matches('emir'), isTrue);
    expect(_uae.matches('ae'), isTrue);
    expect(_uae.matches('+971'), isTrue);
    expect(_uae.matches('india'), isFalse);
    expect(CountryCodes.find(isoCode: 'XX'), CountryCodes.india);
  });

  group('Login page', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    Future<_RecordingRepository> pumpLogin(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final repo = _RecordingRepository();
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
      return repo;
    }

    Future<void> enterPin(WidgetTester tester, String pin) async {
      final boxes = find.descendant(of: find.byType(AppPinInput), matching: find.byType(TextField));
      for (var i = 0; i < pin.length; i++) {
        await tester.enterText(boxes.at(i), pin[i]);
        await tester.pump();
      }
    }

    testWidgets('starts with +91 and sends India by default', (tester) async {
      final repo = await pumpLogin(tester);
      expect(find.text('+91'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '9000000001');
      await enterPin(tester, '1234');
      await tester.ensureVisible(find.text(AppStrings.signIn));
      await tester.tap(find.text(AppStrings.signIn));
      await tester.pumpAndSettle();

      expect(repo.country, CountryCodes.india);
      expect(repo.mobile, '9000000001');
    });

    testWidgets('picking UAE changes the code, the length rule and what is sent', (tester) async {
      final repo = await pumpLogin(tester);

      await tester.tap(find.text('+91'));
      await tester.pumpAndSettle();
      expect(find.byType(CountryPickerSheet), findsOneWidget);

      await tester.enterText(
        find.descendant(of: find.byType(CountryPickerSheet), matching: find.byType(TextField)),
        'emir',
      );
      await tester.pumpAndSettle();
      expect(find.text('India'), findsNothing);
      await tester.tap(find.text('United Arab Emirates'));
      await tester.pumpAndSettle();

      expect(find.byType(CountryPickerSheet), findsNothing);
      expect(find.text('+971'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '500000001');
      await enterPin(tester, '1234');
      await tester.ensureVisible(find.text(AppStrings.signIn));
      await tester.tap(find.text(AppStrings.signIn));
      await tester.pumpAndSettle();

      expect(repo.country?.isoCode, 'AE');
      expect(repo.mobile, '500000001');
    });

    testWidgets('a wrong length for the country shows its own message', (tester) async {
      await pumpLogin(tester);
      await tester.tap(find.text('+91'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Qatar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '1234567');
      await enterPin(tester, '1234');
      await tester.ensureVisible(find.text(AppStrings.signIn));
      await tester.tap(find.text(AppStrings.signIn));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid 8-digit mobile number'), findsOneWidget);
    });
  });
}
