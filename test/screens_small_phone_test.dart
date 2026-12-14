import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/repositories/daily_report_repository.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_daily_report.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_recent_reports_usecase.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/submit_daily_report_usecase.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_form_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_view_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/providers/daily_report_provider.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:provider/provider.dart';

class _FakeLoginRepository implements LoginRepository {
  @override
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  }) async => throw const AppException(AppStrings.invalidCredentials);

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> logout() async {}
}

class _FakeReportRepository implements DailyReportRepository {
  AppException? error;

  _FakeReportRepository({this.error});

  @override
  Future<DailyReportEntity?> getMyReport(String date) async => null;

  @override
  Future<List<DailyReportEntity>> getMyRecentReports({required int days}) async {
    final e = error;
    if (e != null) throw e;
    return [
      for (var i = 1; i <= 3; i++)
        DailyReportEntity(
          id: i,
          date: '2026-11-${(28 - i).toString().padLeft(2, '0')}',
          name: 'Test User',
          role: 'dev',
          data: {'tasks': 'Tasks $i', 'decisions': '', 'notes': ''},
          time: '5:30 PM',
        ),
    ];
  }

  @override
  Future<void> submitReport({required String date, required Map<String, dynamic> data}) async {}
}

const _storage = FlutterSecureStorage();

Future<void> _pump(WidgetTester tester, Widget home, {_FakeReportRepository? reports}) async {
  FlutterSecureStorage.setMockInitialValues({
    'staff_name': 'Muhammed Abdul Rahman Kunjimoideen',
    'staff_role': 'senior_customer_success_and_onboarding_manager',
  });
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final loginRepository = _FakeLoginRepository();
  final reportRepository = reports ?? _FakeReportRepository();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider(create: (_) => RecentMobileStorage(_storage)),
        ChangeNotifierProvider(
          create: (_) => LoginProvider(
            LoginUseCase(loginRepository),
            CheckSessionUseCase(loginRepository),
            LogoutUseCase(loginRepository),
          ),
        ),
        ChangeNotifierProvider(create: (_) => HomeProvider(const TokenStorage(_storage))..start()),
        ChangeNotifierProvider(
          create: (_) => DailyReportProvider(
            GetMyDailyReportUseCase(reportRepository),
            GetMyRecentReportsUseCase(reportRepository),
            SubmitDailyReportUseCase(reportRepository),
          ),
        ),
      ],
      child: MaterialApp(home: Scaffold(body: home)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Login fits, and a wrong PIN shows the error', (tester) async {
    await _pump(tester, const LoginPage());

    // First field is the mobile number, the next four are the PIN boxes.
    await tester.enterText(find.byType(TextFormField).first, '9876543210');
    final pinFields = find.byType(TextField);
    for (var i = 1; i < 5 && i < pinFields.evaluate().length; i++) {
      await tester.enterText(pinFields.at(i), '$i');
    }
    await tester.pumpAndSettle();

    final signIn = find.text(AppStrings.signIn);
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidCredentials), findsOneWidget);
  });

  testWidgets('Daily Report start screen fits with long name and role', (tester) async {
    await _pump(tester, const DailyReportPage());

    expect(find.text(AppStrings.recentReports), findsOneWidget);
  });

  testWidgets('Recent reports offer View (no Edit) and open read-only', (tester) async {
    await _pump(tester, const DailyReportPage());

    final view = find.text(AppStrings.view).first;
    await tester.ensureVisible(view);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsNothing);
    expect(find.byIcon(Icons.visibility_outlined), findsWidgets);

    await tester.tap(view);
    await tester.pumpAndSettle();

    // Read-only page: the answers are shown, there is no form or Submit.
    expect(find.byType(DailyReportViewPage), findsOneWidget);
    expect(find.text('Tasks 1'), findsOneWidget);
    expect(find.text(AppStrings.notAdded), findsNWidgets(2)); // empty decisions + notes
    expect(find.byType(TextField), findsNothing);
    expect(find.text(AppStrings.submit), findsNothing);
  });

  testWidgets('Daily Report shows Retry when recent reports fail', (tester) async {
    await _pump(
      tester,
      const DailyReportPage(),
      reports: _FakeReportRepository(error: const AppException(AppStrings.noInternet)),
    );

    final retry = find.text(AppStrings.retry);
    await tester.ensureVisible(retry);
    expect(find.text(AppStrings.noInternet), findsOneWidget);
  });

  testWidgets('Daily Report form fits on every step', (tester) async {
    await _pump(tester, DailyReportFormPage(date: DateTime(2026, 11, 28)));

    await tester.enterText(find.byType(TextField), 'Finished the staff section');
    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('Key decisions made?'), findsOneWidget);

    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('Notes?'), findsOneWidget);
    expect(find.text(AppStrings.submit), findsOneWidget);
  });

  testWidgets('every step is optional, like the web; no Skip button', (tester) async {
    await _pump(tester, DailyReportFormPage(date: DateTime(2026, 11, 28)));

    // Step 1 empty: Next moves on, no error.
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('Key decisions made?'), findsOneWidget);

    // Step 2 empty: Next moves on as well.
    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('Notes?'), findsOneWidget);

    // Last step: Submit.
    expect(find.text(AppStrings.submit), findsOneWidget);
  });

  testWidgets('sales form: two numbers side by side fit on a small phone', (tester) async {
    await _pump(tester, DailyReportFormPage(date: DateTime(2026, 11, 28), role: 'sales_rep'));

    expect(find.text('How many calls did you make today?'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
    }
    expect(find.text('Demos scheduled / completed?'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('secretary form: payment rows can be added and removed', (tester) async {
    await _pump(tester, DailyReportFormPage(date: DateTime(2026, 11, 28), role: 'secretary'));

    expect(find.text('Payments received today?'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Amount ₹'), findsOneWidget);
    expect(find.text('New'), findsOneWidget); // the type starts on "new"
    expect(find.text(AppStrings.removeRow), findsNothing); // one row cannot be removed

    await tester.ensureVisible(find.text(AppStrings.addAnotherRow));
    await tester.tap(find.text(AppStrings.addAnotherRow));
    await tester.pumpAndSettle();
    expect(find.text('Customer'), findsNWidgets(2));
    expect(find.text(AppStrings.removeRow), findsNWidgets(2));

    await tester.ensureVisible(find.text(AppStrings.removeRow).last);
    await tester.tap(find.text(AppStrings.removeRow).last);
    await tester.pumpAndSettle();
    expect(find.text('Customer'), findsOneWidget);
  });

  testWidgets('a sales report opens read-only with its own questions', (tester) async {
    await _pump(
      tester,
      const DailyReportViewPage(
        report: DailyReportEntity(
          id: 9,
          date: '2026-12-03',
          name: 'Test User',
          role: '',
          data: {'calls_made': 12, 'demos_scheduled': 3, 'notes': ''},
          time: '2026-12-03 18:10:00',
        ),
      ),
    );

    expect(find.text('How many calls did you make today?'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Scheduled: 3'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('the back arrow leaves the form from any step', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<bool>(
              builder: (_) => DailyReportFormPage(date: DateTime(2026, 11, 28), role: 'sales_rep'),
            ),
          ),
          child: const Text('Open form'),
        ),
      ),
    );
    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();

    // Go to step 3, then tap the app bar arrow.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
    }
    expect(find.text('Demos scheduled / completed?'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(find.byType(DailyReportFormPage), findsNothing);
    expect(find.text('Open form'), findsOneWidget);
  });

  testWidgets('leaving a form with typed answers asks first', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<bool>(
              builder: (_) => DailyReportFormPage(date: DateTime(2026, 11, 28)),
            ),
          ),
          child: const Text('Open form'),
        ),
      ),
    );
    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Fixed the login bug');
    await tester.pump();

    // Back arrow: asks, "Keep editing" stays with the answer.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discardReportTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.keepEditing));
    await tester.pumpAndSettle();
    expect(find.text('Fixed the login bug'), findsOneWidget);

    // Back arrow again, "Discard" leaves.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.discard));
    await tester.pumpAndSettle();
    expect(find.byType(DailyReportFormPage), findsNothing);
  });
}
