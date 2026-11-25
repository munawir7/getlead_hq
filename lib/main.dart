import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/network/dio_client.dart';
import 'package:getlead_hq/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:getlead_hq/features/auth/data/repositories/login_repository_impl.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'features/home/presentation/providers/home_provider.dart';
import 'features/tasks/data/datasources/dashboard_remote_datasource.dart';
import 'features/tasks/data/repositories/dashboard_repository_impl.dart';
import 'features/tasks/domain/usecases/get_my_summary_usecase.dart';
import 'features/tasks/presentation/providers/dashboard_provider.dart';
import 'features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'features/tasks/data/repositories/tasks_repository_impl.dart';
import 'features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/create_task_usecase.dart';


 void main() {
  runApp(const MyApp());
 }

  class MyApp extends StatelessWidget {
   const MyApp({super.key});

    @override  
    Widget build(BuildContext context) {
      return MultiProvider(
        providers: [
          Provider<TokenStorage>(
            create: (_)=> const TokenStorage(FlutterSecureStorage()),
            ),
          Provider<Dio>(
           create: (context) => DioClient.create(context.read<TokenStorage>()),
            ),
          Provider<RecentMobileStorage>(
              create: (_) => RecentMobileStorage(FlutterSecureStorage()),),
              ChangeNotifierProvider<HomeProvider> (
                create: (context) => 
                   HomeProvider(context.read<TokenStorage>())..loadStaffName(),
                ),              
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
              create: (context) => TasksProvider(
                GetTasksUsecase(
                  TasksRepositoryImpl(
                    TasksRemoteDatasource(context.read<Dio>())
                  )
                ), CreateTaskUseCase(
                  TasksRepositoryImpl(
                    TasksRemoteDatasource(context.read<Dio>())
                  )
                )
              )),
              ChangeNotifierProvider<TaskDetailProvider>(
                create: (context)=> TaskDetailProvider(
                  GetTaskDetailUsecase(
                    TasksRepositoryImpl(
                      TasksRemoteDatasource(context.read<Dio>())
                    )
                  ),
                  UpdateTaskUsecase(
                    TasksRepositoryImpl(
                      TasksRemoteDatasource(context.read<Dio>()),
                    )
                  ),AddCommentUseCase(
                    TasksRepositoryImpl(
                      TasksRemoteDatasource(context.read<Dio>()),
                    )
                  )
                )),
          ChangeNotifierProvider<LoginProvider>(
            create: (context) => LoginProvider(
              LoginUseCase(
                LoginRepositoryImpl(
                  LoginRemoteDatasourceImpl(context.read<Dio>()),
                  context.read<TokenStorage>(),
                  context.read<RecentMobileStorage>(),
                  
                )
                
              )
            ),
          )
        ],
        child: MaterialApp(
          title: 'Getlead HQ',
          debugShowCheckedModeBanner: false,
          home: LoginPage(),
        ),
        );
    }
  }