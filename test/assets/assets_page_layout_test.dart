import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/role_helper.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_dashboard_provider.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';

const _storage = TokenStorage(FlutterSecureStorage());

/// Sample data, but with no asset assigned to the logged-in user.
class _NoAssetsDatasource extends AssetSampleDatasource {
  _NoAssetsDatasource() : super(_storage);

  @override
  Future<List<AssetEntity>> getMyAssets() async => const [];
}

Future<void> _pump(WidgetTester tester, {required String role, String name = 'Test User', bool noAssets = false}) async {
  FlutterSecureStorage.setMockInitialValues({'staff_name': name, 'staff_role': role});
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final repo = AssetRepositoryImpl(noAssets ? _NoAssetsDatasource() : AssetSampleDatasource(_storage));
  final home = HomeProvider(_storage);
  final dashboard = AssetDashboardProvider(GetAssetDashboardUseCase(repo));
  final list = AssetListProvider(GetAssetsUseCase(repo), GetAssetFilterOptionsUseCase(repo));
  // Real clock: the sample data has a short delay.
  await tester.runAsync(() => Future.wait([home.start(), dashboard.load(), list.load()]));

  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider<AssetRepository>.value(value: repo),
      ChangeNotifierProvider.value(value: home),
      ChangeNotifierProvider.value(value: dashboard),
      ChangeNotifierProvider.value(value: list),
    ],
    child: const MaterialApp(home: Scaffold(body: AssetsPage())),
  ));
  await tester.pump();
}

Future<void> _finish(WidgetTester tester) async {
  // Let the page's own refresh (sample delay, on the test clock) finish.
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  test('admin roles', () {
    expect(isAdminRole('admin'), isTrue);
    expect(isAdminRole(' Super_Admin '), isTrue);
    expect(isAdminRole('junior_flutter_developer'), isFalse);
    expect(isAdminRole(null), isFalse);
  });

  testWidgets('admin: heading "Assets", no QR Labels / Map QR / View All tiles', (tester) async {
    await _pump(tester, role: 'admin');

    expect(find.text('Assets'), findsOneWidget);
    expect(find.textContaining('QR'), findsNothing);
    expect(find.text('View All'), findsNothing);
    await _finish(tester);
  });

  testWidgets('staff: no All Assets section (the API is admin only)', (tester) async {
    await _pump(tester, role: 'junior_flutter_developer');

    await tester.scrollUntilVisible(find.text(AppStrings.myAssets), 400);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();
    expect(find.text(AppStrings.allAssets), findsNothing);
    expect(find.text(AppStrings.allOwners), findsNothing);
    await _finish(tester);
  });

  testWidgets('admin: All Assets with type, status and owner filters', (tester) async {
    await _pump(tester, role: 'admin');

    await tester.scrollUntilVisible(find.text(AppStrings.allOwners), 400);
    expect(find.text(AppStrings.allAssets), findsOneWidget);
    expect(find.text(AppStrings.allTypes), findsOneWidget);
    expect(find.text(AppStrings.allStatus), findsOneWidget);
    expect(find.text(AppStrings.allOwners), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('Load more adds the next page', (tester) async {
    await _pump(tester, role: 'admin');
    await _finish(tester); // the page's own first load
    final before = find.text(AppStrings.showingRange(GetAssetsUseCase.pageSize, 60));
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(before, 600, scrollable: page);
    expect(before, findsOneWidget);

    final loadMore = find.text(AppStrings.loadMore);
    await tester.scrollUntilVisible(loadMore, 200, scrollable: page);
    await tester.drag(page, const Offset(0, -150)); // away from the screen edge
    await tester.pump();
    await tester.tap(loadMore);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    final after = find.text(AppStrings.showingRange(GetAssetsUseCase.pageSize * 2, 60));
    await tester.scrollUntilVisible(after, 600, scrollable: page);
    expect(after, findsOneWidget);
    expect(find.byType(AssetCard), findsWidgets);
    await _finish(tester);
  });

  group('staff: only their own assets', () {
    testWidgets('heading "My Assets", no company overview or charts', (tester) async {
      await _pump(tester, role: 'junior_flutter_developer');

      expect(find.text(AppStrings.myAssets), findsOneWidget);
      expect(find.text(AppStrings.myAssetsSubtitle), findsOneWidget);
      expect(find.byType(AssetStatCard), findsNothing);
      expect(find.text(AppStrings.assetOverview), findsNothing);
      expect(find.byType(AssetsByTypeChart), findsNothing);
      expect(find.byType(StatusBreakdownChart), findsNothing);
      await _finish(tester);
    });

    testWidgets('summary of MY assets and one card per asset', (tester) async {
      await _pump(tester, role: 'junior_flutter_developer');

      // The sample data assigns one asset to the logged-in user.
      expect(find.byType(MyAssetsSummary), findsOneWidget);
      expect(find.text(AppStrings.myAssetsTotal), findsOneWidget);
      expect(find.text(AppStrings.myAssetsNeedsCare), findsOneWidget);
      expect(find.byType(MyAssetCard), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('no assets: friendly empty state', (tester) async {
      await _pump(tester, role: 'junior_flutter_developer', noAssets: true);

      expect(find.byType(MyAssetsEmpty), findsOneWidget);
      expect(find.text(AppStrings.noAssetsAssigned), findsOneWidget);
      expect(find.byType(MyAssetsSummary), findsNothing);
      await _finish(tester);
    });
  });

  test('type icons', () {
    expect(assetTypeLook('Laptop').icon, Icons.laptop_mac);
    expect(assetTypeLook('mobile').icon, Icons.smartphone);
    expect(assetTypeLook('Ups').icon, Icons.battery_charging_full);
    expect(assetTypeLook('something new').icon, Icons.inventory_2_outlined);
  });
}
