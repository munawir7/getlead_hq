import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/currency_helper.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/my_assets_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:provider/provider.dart';

const _storage = TokenStorage(FlutterSecureStorage());

/// Sample data: one asset is assigned to the logged-in user.
class _Datasource extends AssetSampleDatasource {
  final bool empty;
  final bool fails;

  _Datasource({this.empty = false, this.fails = false}) : super(_storage);

  @override
  Future<List<AssetEntity>> getMyAssets() async {
    if (fails) throw const AppException(AppStrings.noInternet);
    return empty ? const [] : super.getMyAssets();
  }
}

Future<void> _pump(WidgetTester tester, {bool empty = false, bool fails = false}) async {
  FlutterSecureStorage.setMockInitialValues({
    'staff_name': 'Test User',
    'staff_role': 'junior_flutter_developer',
  });
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final repo = AssetRepositoryImpl(_Datasource(empty: empty, fails: fails));
  final provider = MyAssetsProvider(GetMyAssetsUseCase(repo));
  // Real clock: the sample data has a short delay.
  await tester.runAsync(provider.load);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AssetRepository>.value(value: repo),
        ChangeNotifierProvider.value(value: provider),
      ],
      child: const MaterialApp(home: Scaffold(body: AssetsPage())),
    ),
  );
  await tester.pump();
}

/// Lets the page's own silent refresh (sample delay) finish.
Future<void> _finish(WidgetTester tester) => tester.pump(const Duration(seconds: 1));

void main() {
  testWidgets('only my assets: summary and one card each, no company data', (tester) async {
    await _pump(tester);

    expect(find.text(AppStrings.myAssets), findsOneWidget);
    expect(find.text(AppStrings.myAssetsSubtitle), findsOneWidget);
    expect(find.byType(MyAssetsSummary), findsOneWidget);
    expect(find.text(AppStrings.myAssetsNeedsCare), findsOneWidget);
    expect(find.byType(MyAssetCard), findsOneWidget);
    // Nothing company-wide.
    expect(find.text(AppStrings.assetOverview), findsNothing);
    await _finish(tester);
  });

  testWidgets('no assets: friendly empty state', (tester) async {
    await _pump(tester, empty: true);

    expect(find.byType(MyAssetsEmpty), findsOneWidget);
    expect(find.text(AppStrings.noAssetsAssigned), findsOneWidget);
    expect(find.byType(MyAssetsSummary), findsNothing);
    await _finish(tester);
  });

  testWidgets('a failed load shows the reason and Retry', (tester) async {
    await _pump(tester, fails: true);

    expect(find.text(AppStrings.noInternet), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('tapping one of my assets opens its details', (tester) async {
    await _pump(tester);

    await tester.tap(find.byType(MyAssetCard));
    await tester.pumpAndSettle();

    expect(find.byType(AssetDetailPage), findsOneWidget);
    expect(find.text(AppStrings.assetDetailsTitle), findsOneWidget);
    expect(find.text(AppStrings.sectionDevice), findsOneWidget);
    // Repair, checkup and assignment history are not shown on mobile.
    expect(find.textContaining('History'), findsNothing);
    expect(find.textContaining('repairs'), findsNothing);
  });

  test('type icons', () {
    expect(assetTypeLook('Laptop').icon, Icons.laptop_mac);
    expect(assetTypeLook('mobile').icon, Icons.smartphone);
    expect(assetTypeLook('Ups').icon, Icons.battery_charging_full);
    expect(assetTypeLook('something new').icon, Icons.inventory_2_outlined);
  });

  test('money uses lakh and crore like the web', () {
    expect(formatInrCompact(0), '₹0');
    expect(formatInrCompact(8500), '₹8.5K');
    expect(formatInrCompact(524000), '₹5.24L');
    expect(formatInrCompact(23000000), '₹2.30Cr');
  });

  test('exact rupees with Indian grouping (asset details)', () {
    expect(formatInr(0), '₹0');
    expect(formatInr(850), '₹850');
    expect(formatInr(78500), '₹78,500');
    expect(formatInr(125000), '₹1,25,000');
    expect(formatInr(23000000), '₹2,30,00,000');
    expect(formatInr(78500.5), '₹78,500.50');
  });
}
