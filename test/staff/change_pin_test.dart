import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/usecases/change_pin_usecase.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/change_pin_dialog.dart';

import 'staff_test_helpers.dart';

void main() {
  group('ChangePinUseCase rules (web "Change Password")', () {
    final useCase = ChangePinUseCase(
      StaffRepositoryImpl(StaffSampleDatasource(const TokenStorage(FlutterSecureStorage()))),
    );

    test('the PIN must be exactly 4 digits', () {
      for (final bad in ['', '123', '12345', '12a4', '    ']) {
        expect(
          () => useCase(newPin: bad, confirmPin: bad),
          throwsA(
            isA<AppException>().having((e) => e.message, 'message', AppStrings.pinMustBeFourDigits),
          ),
          reason: '"$bad" should be refused',
        );
      }
    });

    test('both PINs must match', () {
      expect(
        () => useCase(newPin: '1234', confirmPin: '1243'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.pinsDoNotMatch)),
      );
    });

    test('a valid matching PIN is saved', () async {
      await expectLater(useCase(newPin: '4821', confirmPin: '4821'), completes);
    });
  });

  group('Change Password popup on the Profile', () {
    Future<void> openPopup(WidgetTester tester) async {
      await pumpStaffPage(tester);
      await tapStaffTab(tester, AppStrings.profile);
      final button = find.text(AppStrings.changePin);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('opens with both PIN fields, help text and buttons', (tester) async {
      await openPopup(tester);

      expect(find.byType(ChangePinDialog), findsOneWidget);
      expect(find.text(AppStrings.newPinLabel), findsOneWidget);
      expect(find.text(AppStrings.confirmPinLabel), findsOneWidget);
      expect(find.text(AppStrings.pinHelp), findsOneWidget);
      expect(find.text(AppStrings.updatePin), findsOneWidget);
    });

    testWidgets('different PINs show an error and keep the popup open', (tester) async {
      await openPopup(tester);
      final fields = find.descendant(
        of: find.byType(ChangePinDialog),
        matching: find.byType(TextField),
      );

      await tester.enterText(fields.at(0), '1234');
      await tester.enterText(fields.at(1), '9999');
      await tester.tap(find.text(AppStrings.updatePin));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.pinsDoNotMatch), findsOneWidget);
      expect(find.byType(ChangePinDialog), findsOneWidget);
    });

    testWidgets('only digits, at most 4, can be typed', (tester) async {
      await openPopup(tester);
      final field = find
          .descendant(of: find.byType(ChangePinDialog), matching: find.byType(TextField))
          .first;

      await tester.enterText(field, '12ab345');
      expect(tester.widget<TextField>(field).controller!.text, '1234');
    });

    testWidgets('matching PINs close the popup and confirm the update', (tester) async {
      await openPopup(tester);
      final fields = find.descendant(
        of: find.byType(ChangePinDialog),
        matching: find.byType(TextField),
      );

      await tester.enterText(fields.at(0), '4821');
      await tester.enterText(fields.at(1), '4821');
      await tester.tap(find.text(AppStrings.updatePin));
      await tester.pumpAndSettle();

      expect(find.byType(ChangePinDialog), findsNothing);
      expect(find.text(AppStrings.pinUpdated), findsOneWidget);
    });
  });
}
