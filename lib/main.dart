import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/app_navigator.dart';
import 'package:getlead_hq/core/network/dio_client.dart';
import 'package:getlead_hq/core/session/app_session.dart';
import 'package:getlead_hq/core/widgets/app_error_fallback.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/theme/app_theme.dart';

import 'package:getlead_hq/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:getlead_hq/features/auth/data/repositories/login_repository_impl.dart';
import 'package:getlead_hq/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/auth/presentation/pages/splash_page.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';

import 'package:getlead_hq/features/home/presentation/pages/home_page.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';

import 'package:getlead_hq/features/tasks/data/datasources/dashboard_remote_datasource.dart';
import 'package:getlead_hq/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:getlead_hq/features/tasks/data/repositories/dashboard_repository_impl.dart';
import 'package:getlead_hq/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_my_summary_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/dashboard_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';

import 'package:getlead_hq/features/daily_report/data/datasources/daily_report_remote_datasource.dart';
import 'package:getlead_hq/features/daily_report/data/repositories/daily_report_repository_impl.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_daily_report.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/get_my_recent_reports_usecase.dart';
import 'package:getlead_hq/features/daily_report/domain/usecases/submit_daily_report_usecase.dart';
import 'package:getlead_hq/features/daily_report/presentation/providers/daily_report_provider.dart';

import 'package:getlead_hq/features/assets/data/datasources/asset_api_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_dashboard_provider.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_list_provider.dart';

import 'package:getlead_hq/features/staff/data/datasources/attendance_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/attendance_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/repositories/attendance_repository.dart';
import 'package:getlead_hq/features/staff/domain/usecases/attendance_usecases.dart';
import 'package:getlead_hq/features/staff/domain/usecases/dashboard_usecases.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_dashboard_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/attendance_provider.dart';
import 'package:getlead_hq/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';
import 'package:getlead_hq/features/staff/domain/usecases/apply_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/cancel_leave_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/change_pin_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_leave_overview_usecase.dart';
import 'package:getlead_hq/features/staff/domain/usecases/get_my_profile_usecase.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';

void main() {
  // Last line of defence: an unexpected error is logged (debug builds only)
  // instead of closing the app. Error details never reach the screen.
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('Unhandled error: ${error.runtimeType}');
    return true;
  };
  if (kReleaseMode) {
    // A broken widget shows a short note instead of a grey box.
    ErrorWidget.builder = (_) => const AppErrorFallback();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---- Core ----
        Provider<TokenStorage>(
          create: (_) => const TokenStorage(FlutterSecureStorage()),
        ),
        Provider<RecentMobileStorage>(
          create: (_) => RecentMobileStorage(const FlutterSecureStorage()),
        ),
        Provider<Dio>(
          create: (context) => DioClient.create(
            context.read<TokenStorage>(),
            onUnauthorized: () => AppSession.end(
              message: AppStrings.sessionExpired,
            ),
          ),
        ),

        // ---- Auth ----
        ChangeNotifierProvider<LoginProvider>(
          create: (context) {
            final repository = LoginRepositoryImpl(
              LoginRemoteDatasourceImpl(context.read<Dio>()),
              context.read<TokenStorage>(),
              context.read<RecentMobileStorage>(),
            );
            return LoginProvider(
              LoginUseCase(repository),
              CheckSessionUseCase(repository),
              LogoutUseCase(repository),
            );
          },
        ),
      ],
      // Everything below holds the logged-in user's data. It is created
      // again for every session (AppSession.generation), so nothing of the
      // previous user is left after logout or an expired login.
      child: ValueListenableBuilder<int>(
        valueListenable: AppSession.generation,
        builder: (context, generation, _) => _sessionScope(generation),
      ),
    );
  }

  Widget _sessionScope(int generation) {
    return MultiProvider(
      key: ValueKey(generation),
      providers: [
        // ---- Repositories (one shared instance each) ----
        Provider<TasksRepository>(
          create: (context) =>
              TasksRepositoryImpl(TasksRemoteDatasource(context.read<Dio>())),
        ),

        // ---- Home ----
        ChangeNotifierProvider<HomeProvider>(
          create: (context) => HomeProvider(context.read<TokenStorage>()),
        ),

        // ---- Tasks ----
        ChangeNotifierProvider<DashboardProvider>(
          create: (context) => DashboardProvider(
            GetMySummaryUseCase(
              DashboardRepositoryImpl(
                DashboardRemoteDatasourceImpl(context.read<Dio>()),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider<TasksProvider>(
          create: (context) {
            final repository = context.read<TasksRepository>();
            return TasksProvider(
              GetTasksUsecase(repository),
              CreateTaskUseCase(repository),
            );
          },
        ),
        ChangeNotifierProvider<TaskDetailProvider>(
          create: (context) {
            final repository = context.read<TasksRepository>();
            return TaskDetailProvider(
              GetTaskDetailUsecase(repository),
              UpdateTaskUsecase(repository),
              AddCommentUseCase(repository),
            );
          },
        ),

        // ---- Daily report ----
        ChangeNotifierProvider<DailyReportProvider>(
          create: (context) {
            final repository = DailyReportRepositoryImpl(
              DailyReportRemoteDatasource(context.read<Dio>()),
              context.read<TokenStorage>(),
            );
            return DailyReportProvider(
              GetMyDailyReportUseCase(repository),
              GetMyRecentReportsUseCase(repository),
              SubmitDailyReportUseCase(repository),
            );
          },
        ),

        // ---- Staff (HR) ----
        // Live: profile, Change PIN, leave balances / requests / apply.
        Provider<StaffRepository>(
          create: (context) => StaffRepositoryImpl(
            StaffApiDatasource(
              context.read<Dio>(),
              fallback: StaffSampleDatasource(context.read<TokenStorage>()),
            ),
          ),
        ),
        ChangeNotifierProvider<StaffProfileProvider>(
          create: (context) =>
              StaffProfileProvider(
                GetMyProfileUseCase(context.read<StaffRepository>()),
                ChangePinUseCase(context.read<StaffRepository>()),
              ),
        ),
        ChangeNotifierProvider<LeaveProvider>(
          create: (context) {
            final repository = context.read<StaffRepository>();
            return LeaveProvider(
              GetLeaveOverviewUseCase(repository),
              ApplyLeaveUseCase(repository),
              CancelLeaveUseCase(repository),
            );
          },
        ),
        // Live: GET /attendance/my (records, summary, today, yearly chart)
        // and POST /attendance/check-in, /attendance/check-out.
        Provider<AttendanceRepository>(
          create: (context) => AttendanceRepositoryImpl(AttendanceApiDatasource(context.read<Dio>())),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (context) {
            final repository = context.read<AttendanceRepository>();
            return AttendanceProvider(
              GetTodayAttendanceUseCase(repository),
              GetAttendanceMonthUseCase(repository),
              CheckInUseCase(repository),
              CheckOutUseCase(repository),
            );
          },
        ),
        ChangeNotifierProvider<StaffDashboardProvider>(
          create: (context) {
            final attendance = context.read<AttendanceRepository>();
            final staff = context.read<StaffRepository>();
            return StaffDashboardProvider(
              GetAttendanceMonthUseCase(attendance),
              GetLeaveOverviewUseCase(staff),
              GetYearlyAttendanceUseCase(attendance),
              GetYearlyLeaveUseCase(staff),
            );
          },
        ),

        // ---- Assets ----
        // Live: My Assets, All Assets (admins), details and the dashboard.
        Provider<AssetRepository>(
          create: (context) => AssetRepositoryImpl(
            AssetApiDatasource(context.read<Dio>(), context.read<TokenStorage>()),
          ),
        ),
        ChangeNotifierProvider<AssetDashboardProvider>(
          create: (context) =>
              AssetDashboardProvider(GetAssetDashboardUseCase(context.read<AssetRepository>())),
        ),
        ChangeNotifierProvider<AssetListProvider>(
          create: (context) {
            final repository = context.read<AssetRepository>();
            return AssetListProvider(
              GetAssetsUseCase(repository),
              GetAssetFilterOptionsUseCase(repository),
            );
          },
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: AppNavigator.navigatorKey,
        scaffoldMessengerKey: AppNavigator.messengerKey,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.login: (_) => const LoginPage(),
          AppRoutes.home: (_) => const HomePage(),
        },
      ),
    );
  }
}
