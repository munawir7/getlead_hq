import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/network/dio_client.dart';
import 'package:getlead_hq/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:getlead_hq/features/auth/data/repositories/login_repository_impl.dart';
import 'package:getlead_hq/features/auth/domain/usecases/login_usecase.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';

 void main() {
  runApp(const MyApp());
 }

  class MyApp extends StatelessWidget {
   const MyApp({super.key});

    @override  
    Widget build(BuildContext context) {
      return MultiProvider(
        providers: [
          Provider<Dio>(create: (_) => DioClient.create()),
          Provider<TokenStorage>(
            create: (_)=> const TokenStorage(FlutterSecureStorage()),
            
            ),
            Provider<RecentMobileStorage>(
              create: (_) => RecentMobileStorage(FlutterSecureStorage()),),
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