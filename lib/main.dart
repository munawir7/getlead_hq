import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/app_navigator.dart';
import 'package:getlead_hq/core/network/dio_client.dart';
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

void main() {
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
            onUnauthorized: () => AppNavigator.resetToLogin(
              message: AppStrings.sessionExpired,
            ),
          ),
        ),

        // ---- Repositories (one shared instance each) ----
        Provider<TasksRepository>(
          create: (context) =>
              TasksRepositoryImpl(TasksRemoteDatasource(context.read<Dio>())),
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
