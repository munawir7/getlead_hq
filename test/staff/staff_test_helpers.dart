import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/attendance_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/attendance_repository_impl.dart';
import 'package:getlead_hq/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/usecases/apply_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/cancel_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/change_pin_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:getlead_hq/features/staff/domain/usecases/dashboard_usecases.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_leave_overview_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_my_profile_usecase.dart';
import 'package:getlead_hq/features/staff/presentation/pages/staff_page.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_dashboard_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_section_tabs.dart';

/// All Staff Section providers on sample data, wired like main.dart.
class StaffTestProviders {
  final staffRepository = StaffRepositoryImpl(
    StaffSampleDatasource(const TokenStorage(FlutterSecureStorage())),
  );
  final attendanceRepository = AttendanceRepositoryImpl(AttendanceSampleDatasource());

  late final profile = StaffProfileProvider(
    GetMyProfileUseCase(staffRepository),
    ChangePinUseCase(staffRepository),
  );
  late final leave = LeaveProvider(
    GetLeaveOverviewUseCase(staffRepository),
    ApplyLeaveUseCase(staffRepository),
    CancelLeaveUseCase(staffRepository),
  );
  late final attendance = AttendanceProvider(
    GetTodayAttendanceUseCase(attendanceRepository),
    GetAttendanceMonthUseCase(attendanceRepository),
    CheckInUseCase(attendanceRepository),
    CheckOutUseCase(attendanceRepository),
  );
  late final dashboard = StaffDashboardProvider(
    GetAttendanceMonthUseCase(attendanceRepository),
    GetLeaveOverviewUseCase(staffRepository),
    GetYearlyAttendanceUseCase(attendanceRepository),
    GetYearlyLeaveUseCase(staffRepository),
  );
}

/// Taps a section in the Staff tab bar (not same-named text elsewhere).
Future<void> tapStaffTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(StaffSectionTabs), matching: find.text(label)));
  await tester.pumpAndSettle();
}

/// Pumps StaffPage on a small 360 x 780 phone. Any layout overflow fails
/// the test automatically.
Future<StaffTestProviders> pumpStaffPage(
  WidgetTester tester, {
  double textScale = 1,
  String name = 'Test User',
  String role = 'junior_flutter_developer',
}) async {
  FlutterSecureStorage.setMockInitialValues({'staff_name': name, 'staff_role': role});
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final p = StaffTestProviders();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: p.profile),
        ChangeNotifierProvider.value(value: p.leave),
        ChangeNotifierProvider.value(value: p.attendance),
        ChangeNotifierProvider.value(value: p.dashboard),
      ],
      child: const MaterialApp(home: Scaffold(body: StaffPage())),
    ),
  );
  await tester.pumpAndSettle();
  return p;
}
