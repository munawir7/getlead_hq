import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/currency_helper.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_dashboard_provider.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';

AssetRepositoryImpl _repository() =>
    AssetRepositoryImpl(AssetSampleDatasource(const TokenStorage(FlutterSecureStorage())));

AssetListProvider _listProvider([AssetRepositoryImpl? repo]) {
  final r = repo ?? _repository();
  return AssetListProvider(GetAssetsUseCase(r), GetAssetFilterOptionsUseCase(r));
}

void main() {
  // The company overview and charts are for admins.
  setUp(() => FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User', 'staff_role': 'admin'}));

  group('formatInrCompact', () {
    test('uses lakh and crore like the web', () {
      expect(formatInrCompact(0), '₹0');
      expect(formatInrCompact(950), '₹950');
      expect(formatInrCompact(8500), '₹8.5K');
      expect(formatInrCompact(524000), '₹5.24L');
      expect(formatInrCompact(23000000), '₹2.30Cr');
    });
  });

  group('Asset summary', () {
    test('counts add up and My Assets contains the user\'s asset', () async {
      final dashboard = await GetAssetDashboardUseCase(_repository())();
      final s = dashboard.summary!;

      expect(s.byType.fold<int>(0, (sum, e) => sum + e.value), s.totalAssets);
      expect(s.byStatus.values.fold<int>(0, (sum, v) => sum + v), s.totalAssets);
      expect(s.activeAssets, s.byStatus[AssetStatus.active]);
      expect(s.byType.first.value >= s.byType.last.value, isTrue); // biggest first
      expect(dashboard.myAssets.single.ownerName, 'Test User');
    });
  });

  group('AssetListProvider', () {
    test('loads 25 at a time until everything is shown', () async {
      final list = _listProvider();
      await list.load();
      expect(list.items, hasLength(25));
      expect(list.total, 60);
      expect(list.hasMore, isTrue);

      await list.loadMore();
      await list.loadMore();
      expect(list.items, hasLength(60));
      expect(list.hasMore, isFalse);

      await list.loadMore(); // nothing more to load
      expect(list.items, hasLength(60));
    });

    test('search and filters narrow the list; Clear keeps the search text', () async {
      final list = _listProvider();
      await list.load();

      await list.search('printer');
      expect(list.items, isNotEmpty);
      expect(
        list.items.every((a) => '${a.name} ${a.brand} ${a.serialNumber} ${a.tag}'
            .toLowerCase()
            .contains('printer')),
        isTrue,
      );

      await list.setType('laptop');
      expect(list.items.every((a) => a.type == 'laptop'), isTrue);
      expect(list.hasDropdownFilters, isTrue);

      await list.clearFilters();
      expect(list.hasDropdownFilters, isFalse);
      expect(list.filter.query, 'printer');
    });

    test('a slow older search never replaces a newer one', () async {
      final list = _listProvider();
      final older = list.search('laptop'); // older request
      final newer = list.search('mouse'); // newer request wins
      await Future.wait([older, newer]);

      expect(list.filter.query, 'mouse');
      expect(list.items.every((a) => a.name.toLowerCase().contains('mouse')), isTrue);
    });
  });

  group('Assets screens on a small phone with a 130% font', () {
    Future<void> pump(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final repo = _repository();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AssetRepository>.value(value: repo),
            ChangeNotifierProvider(create: (_) => AssetDashboardProvider(GetAssetDashboardUseCase(repo))),
            ChangeNotifierProvider(create: (_) => _listProvider(repo)),
            ChangeNotifierProvider(create: (_) => HomeProvider(const TokenStorage(FlutterSecureStorage()))..start()),
          ],
          child: MaterialApp(home: Scaffold(body: home)),
        ),
      );
      await tester.pumpAndSettle();
      // The role arrives after the first frame and the page loads again for
      // the admin view; let that second (sample-delayed) load finish too.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    testWidgets('dashboard shows cards, both charts and My Assets', (tester) async {
      await pump(tester, const AssetsPage());

      expect(find.text(AppStrings.totalAssets.toUpperCase()), findsOneWidget);

      await tester.scrollUntilVisible(find.byType(AssetsByTypeChart), 300);
      expect(find.byType(AssetsByTypeChart), findsOneWidget);
      await tester.scrollUntilVisible(find.byType(StatusBreakdownChart), 300);
      expect(find.byType(StatusBreakdownChart), findsOneWidget);

      final myAssets = find.text(AppStrings.myAssets);
      await tester.scrollUntilVisible(myAssets, 300);
      expect(myAssets, findsOneWidget);
    });

    testWidgets('tapping the donut or a legend row shows "Status: n (x%)"', (tester) async {
      await pump(tester, const AssetsPage());
      final dashboard = await tester.runAsync(() => GetAssetDashboardUseCase(_repository())());
      final byStatus = dashboard!.summary!.byStatus;
      final total = byStatus.values.fold<int>(0, (s, v) => s + v);
      String share(AssetStatus s) =>
          AppStrings.statusShare(s.label, byStatus[s]!, byStatus[s]! * 100 / total);

      await tester.scrollUntilVisible(find.byType(StatusBreakdownChart), 300);
      await tester.pumpAndSettle();

      // Tap the ring just right of 12 o'clock: the start of the biggest
      // slice (Active). The 150 px chart has its ring 45–69 px from centre.
      final chart = tester.getTopLeft(find.byType(PieChart));
      await tester.tapAt(chart + const Offset(75 + 28.5, 75 - 49.4));
      await tester.pump();
      expect(find.text(share(AssetStatus.active)), findsOneWidget);

      // Thin slices are easier from the legend.
      await tester.tap(find.textContaining('${AssetStatus.inRepair.label} ·')); // the legend row, not a card badge
      await tester.pump();
      expect(find.text(share(AssetStatus.inRepair)), findsOneWidget);
      expect(find.text(share(AssetStatus.active)), findsNothing);

      // Hides by itself.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(share(AssetStatus.inRepair)), findsNothing);
    });

    testWidgets('tapping a type bar shows its name and asset count', (tester) async {
      await pump(tester, const AssetsPage());
      // Real clock: the sample data has a short delay that the paused test
      // clock would otherwise never finish.
      final dashboard = await tester.runAsync(() => GetAssetDashboardUseCase(_repository())());
      final top = dashboard!.summary!.byType.first; // biggest type is the first bar

      // The chart is below the screen; scroll to it before picking a bar.
      await tester.scrollUntilVisible(find.byType(AssetsByTypeChart), 300);
      await tester.pumpAndSettle();
      final firstBar = find.descendant(
        of: find.byType(AssetsByTypeChart),
        matching: find.byType(Tooltip),
      ).first;
      await tester.ensureVisible(firstBar);
      await tester.pumpAndSettle();
      await tester.tap(firstBar);
      await tester.pump(const Duration(milliseconds: 300));

      // Tooltip like the web: "<type>" and "<n> assets".
      expect(find.textContaining(AppStrings.assetCount(top.value)), findsOneWidget);

      // It hides again by itself after a moment.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.textContaining(AppStrings.assetCount(top.value)), findsNothing);
    });

    testWidgets('tapping one of My Assets opens its details', (tester) async {
      await pump(tester, const AssetsPage());
      final page = find.byType(Scrollable).first;

      final card = find.byType(MyAssetCard);
      await tester.scrollUntilVisible(card, 300, scrollable: page);
      await tester.ensureVisible(card.first);
      await tester.pumpAndSettle();
      await tester.tap(card.first);
      await tester.pumpAndSettle();

      // Opens the full detail page.
      expect(find.byType(AssetDetailPage), findsOneWidget);
      expect(find.text(AppStrings.brand.toUpperCase()), findsOneWidget);
    });
  });
}
