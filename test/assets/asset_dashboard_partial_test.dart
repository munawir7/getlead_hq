import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_summary_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_dashboard_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';

/// Sample data, but the dashboard numbers fail like the real web route
/// does today, and/or My Assets fails.
class _Datasource extends AssetSampleDatasource {
  final bool summaryFails;
  final bool myAssetsFails;

  _Datasource({this.summaryFails = false, this.myAssetsFails = false})
      : super(const TokenStorage(FlutterSecureStorage()));

  @override
  Future<AssetSummaryEntity> getSummary() async {
    if (summaryFails) throw const AppException(AppStrings.assetDashboardUnavailable);
    return super.getSummary();
  }

  @override
  Future<List<AssetEntity>> getMyAssets() async {
    if (myAssetsFails) throw const AppException(AppStrings.noInternet);
    return super.getMyAssets();
  }
}

void main() {
  // The company overview and charts are for admins.
  setUp(() => FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User', 'staff_role': 'admin'}));

  group('GetAssetDashboardUseCase', () {
    test('dashboard numbers fail: My Assets still loads', () async {
      final repo = AssetRepositoryImpl(_Datasource(summaryFails: true));
      final dashboard = await GetAssetDashboardUseCase(repo)();

      expect(dashboard.summary, isNull);
      expect(dashboard.summaryError, AppStrings.assetDashboardUnavailable);
      expect(dashboard.myAssets, isNotEmpty);
    });

    test('My Assets fails: the whole call fails', () async {
      final repo = AssetRepositoryImpl(_Datasource(myAssetsFails: true));
      expect(GetAssetDashboardUseCase(repo)(), throwsA(isA<AppException>()));
    });
  });

  testWidgets('Assets page: notice card for the numbers, My Assets below it', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final repo = AssetRepositoryImpl(_Datasource(summaryFails: true));
    final provider = AssetDashboardProvider(GetAssetDashboardUseCase(repo));
    await tester.runAsync(provider.load);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AssetRepository>.value(value: repo),
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => AssetListProvider(GetAssetsUseCase(repo), GetAssetFilterOptionsUseCase(repo))),
          ChangeNotifierProvider(create: (_) => HomeProvider(const TokenStorage(FlutterSecureStorage()))..start()),
        ],
        child: const MaterialApp(home: Scaffold(body: AssetsPage())),
      ),
    );
    // The role (admin) arrives, then the page loads again for the admin view.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.assetOverview), findsOneWidget);
    expect(find.text(AppStrings.assetDashboardUnavailable), findsOneWidget);
    expect(find.byType(AssetStatCard), findsNothing);

    await tester.scrollUntilVisible(find.text(AppStrings.myAssets), 300, scrollable: find.byType(Scrollable).first);
    await tester.scrollUntilVisible(find.byType(MyAssetCard), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byType(MyAssetCard), findsWidgets);

    // Let the page's silent refresh (sample delay) finish.
    await tester.pump(const Duration(seconds: 1));
  });
}
