import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/qr_label_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/domain/usecases/qr_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:getlead_hq/features/assets/presentation/pages/map_qr_page.dart';
import 'package:getlead_hq/features/assets/presentation/pages/qr_labels_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:getlead_hq/features/assets/presentation/providers/qr_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/qr_widgets.dart';

AssetRepositoryImpl _repository() =>
    AssetRepositoryImpl(AssetSampleDatasource(const TokenStorage(FlutterSecureStorage())));

QrProvider _qr(AssetRepositoryImpl repo) =>
    QrProvider(GetQrLabelsUseCase(repo), FindAssetByQrUseCase(repo), MapQrUseCase(repo));

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User'}));

  group('QrCodeParser', () {
    test('reads the code from a plain label or a URL', () {
      expect(QrCodeParser.parse('GL-0007'), 'GL-0007');
      expect(QrCodeParser.parse('  https://hq.getlead.co.uk/qr/gl-0042 '), 'GL-0042');
    });

    test('rejects anything that is not a Getlead label', () {
      expect(QrCodeParser.parse('hello world'), isNull);
      expect(QrCodeParser.parse(''), isNull);
      expect(QrCodeParser.parse(null), isNull);
    });
  });

  group('formatElapsed', () {
    test('matches the web format', () {
      expect(formatElapsed(DateTime(2026, 6, 30), DateTime(2026, 12, 1)), '5m 1d');
      expect(formatElapsed(DateTime(2024, 1, 15), DateTime(2026, 3, 20)), '2y 2m');
      expect(formatElapsed(DateTime(2026, 11, 20), DateTime(2026, 11, 28)), '8d');
      expect(formatElapsed(DateTime(2026, 11, 28), DateTime(2026, 11, 28)), '0d');
    });
  });

  test('sample notes show the invoice and then the purchase date, like the web', () async {
    final asset = (await _repository().getAssetDetail(20)).asset; // 20 has notes
    final purchase = asset.purchaseDate!;
    final date = '${purchase.day.toString().padLeft(2, '0')}/'
        '${purchase.month.toString().padLeft(2, '0')}/${purchase.year}';

    expect(asset.notes, startsWith('INVOICE : '));
    expect(asset.notes, endsWith(' / DATE : $date'));
  });

  group('QR mapping rules', () {
    late AssetRepositoryImpl repo;
    late MapQrUseCase mapQr;

    setUp(() {
      repo = _repository();
      mapQr = MapQrUseCase(repo);
    });

    Future<dynamic> asset(int id) async => (await repo.getAssetDetail(id)).asset;

    test('maps a free label, and scanning it then finds the asset', () async {
      final a = await asset(10);
      expect(await mapQr(rawScan: 'GL-0050', asset: a), 'GL-0050');

      final found = await FindAssetByQrUseCase(repo)('GL-0050');
      expect(found.asset?.id, 10);
      expect((await repo.getAssetDetail(10)).asset.qrCode, 'GL-0050');
    });

    test('a label already on another asset is refused', () async {
      expect(
        () async => mapQr(rawScan: 'GL-0001', asset: await asset(10)),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('AST-001'))),
      );
    });

    test('an asset that already has a label cannot get a second one', () async {
      expect(
        () async => mapQr(rawScan: 'GL-0099', asset: await asset(1)), // asset 1 has GL-0001
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.assetAlreadyHasQr('GL-0001'))),
      );
    });

    test('non-label scans and unknown labels are refused', () async {
      final a = await asset(10);
      expect(() => mapQr(rawScan: 'random text', asset: a), throwsA(isA<AppException>()));
      expect(
        () => mapQr(rawScan: 'GL-9999', asset: a),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.unknownLabel('GL-9999'))),
      );
    });
  });

  group('QrProvider', () {
    test('an unmapped scan returns the code without an asset', () async {
      final qr = _qr(_repository());
      final result = await qr.find('GL-0100');
      expect(result?.code, 'GL-0100');
      expect(result?.asset, isNull);
    });

    test('a bad scan gives a clear error instead of throwing', () async {
      final qr = _qr(_repository());
      expect(await qr.find('not a label'), isNull);
      expect(qr.actionError, AppStrings.notAGetleadLabel);
    });

    test('mapping updates the labels and the mappings list', () async {
      final repo = _repository();
      final qr = _qr(repo);
      await qr.load();
      expect(qr.mappings, hasLength(3));

      final a = (await repo.getAssetDetail(12)).asset;
      expect(await qr.mapQr(rawScan: 'GL-0120', asset: a), 'GL-0120');
      expect(qr.mappings.map((l) => l.code), contains('GL-0120'));

      qr.setMappedFilter(false);
      expect(qr.labels.every((l) => !l.isMapped), isTrue);
      expect(qr.labels, hasLength(200 - 4));
    });
  });

  group('QR Labels paging (50 per page, like the web)', () {
    test('200 labels make 4 pages of 50', () async {
      final qr = _qr(_repository());
      await qr.load();

      expect(qr.pageCount, 4);
      expect(qr.pageLabels.first.code, 'GL-0001');
      expect(qr.pageLabels.last.code, 'GL-0050');

      qr.setPage(2);
      expect(qr.pageLabels.first.code, 'GL-0051');
      expect(qr.pageLabels.last.code, 'GL-0100');

      qr.setPage(4);
      expect(qr.pageLabels.last.code, 'GL-0200');
      expect(qr.pageLabels, hasLength(50));
    });

    test('a filter starts again at page 1; pages outside the range are ignored', () async {
      final qr = _qr(_repository());
      await qr.load();
      qr.setPage(3);

      qr.setMappedFilter(true); // only the 3 sample mappings
      expect(qr.page, 1);
      expect(qr.pageCount, 1);
      expect(qr.pageLabels, hasLength(3));

      qr.setPage(9);
      expect(qr.page, 1);
    });
  });

  group('QR label size columns', () {
    // Available width = screen width minus the page padding (2 × 24).
    final screens = {'360 dp phone': 312.0, '411 dp phone': 363.0, '430 dp phone': 382.0};

    for (final entry in screens.entries) {
      test('${entry.key}: Small 4, Medium 3, Large 2 per row', () {
        expect(QrLabelSize.small.columnsFor(entry.value), 4);
        expect(QrLabelSize.medium.columnsFor(entry.value), 3);
        expect(QrLabelSize.large.columnsFor(entry.value), 2);
      });
    }

    test('a tablet fits more labels, still Small > Medium > Large', () {
      const tablet = 720.0 - 48;
      expect(QrLabelSize.small.columnsFor(tablet), 8);
      expect(QrLabelSize.medium.columnsFor(tablet), 6);
      expect(QrLabelSize.large.columnsFor(tablet), 4);
    });
  });

  group('QR and detail screens on a small phone with a 130% font', () {
    Future<AssetRepositoryImpl> pump(WidgetTester tester, Widget home, {double width = 360}) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final repo = _repository();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AssetRepository>.value(value: repo),
            ChangeNotifierProvider(create: (_) => _qr(repo)),
            ChangeNotifierProvider(
              create: (_) => AssetListProvider(GetAssetsUseCase(repo), GetAssetFilterOptionsUseCase(repo)),
            ),
          ],
          child: MaterialApp(home: home),
        ),
      );
      await tester.pumpAndSettle();
      return repo;
    }

    // 17: in repair (repair history), 20: checkup + remarks + notes,
    // 6: assigned with a previous assignment, 1: has a QR label.
    for (final id in [1, 6, 17, 20]) {
      testWidgets('asset detail $id fits and shows every section', (tester) async {
        await pump(tester, AssetDetailPage(assetId: id));

        expect(find.text(AppStrings.brand.toUpperCase()), findsOneWidget);
        await tester.scrollUntilVisible(find.textContaining(AppStrings.checkupHistory), 300);
        expect(find.textContaining(AppStrings.checkupHistory), findsOneWidget);
      });
    }

    testWidgets('QR Labels grid shows codes and opens a label', (tester) async {
      await pump(tester, const QrLabelsPage());

      expect(find.text(AppStrings.qrCodesCount(200)), findsOneWidget);
      await tester.tap(find.byType(QrLabelTile).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.openAsset), findsOneWidget); // GL-0001 is mapped
    });

    // 411 dp is a common phone width (it was where Large looked like Medium).
    for (final width in [360.0, 411.0]) {
    testWidgets('label size at $width dp: Medium by default, Small more, Large fewer', (tester) async {
      await pump(tester, const QrLabelsPage(), width: width);
      double tileWidth() => tester.getSize(find.byType(QrLabelTile).first).width;

      expect(find.text(AppStrings.labelMedium), findsOneWidget);
      final medium = tileWidth();

      Future<void> choose(String option) async {
        await tester.tap(find.text(_currentSizeLabel(tester)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(option).last);
        await tester.pumpAndSettle();
      }

      await choose(AppStrings.labelSmall);
      expect(tileWidth(), lessThan(medium));

      await choose(AppStrings.labelLarge);
      expect(tileWidth(), greaterThan(medium));
    });
    }

    testWidgets('page buttons 1–4 switch between sets of 50 labels', (tester) async {
      await pump(tester, const QrLabelsPage());

      expect(find.text('GL-0001'), findsOneWidget);

      final pageTwo = find.text('2');
      await tester.scrollUntilVisible(pageTwo, 600);
      await tester.tap(pageTwo);
      await tester.pumpAndSettle();

      // Page 2 starts at the top with GL-0051; page 1 labels are gone.
      expect(find.text('GL-0051'), findsOneWidget);
      expect(find.text('GL-0001'), findsNothing);
    });

    testWidgets('Map QR lists the mappings', (tester) async {
      await pump(tester, const MapQrPage());

      expect(find.text('GL-0001'), findsOneWidget);
      expect(find.text(AppStrings.scanAndMap), findsOneWidget);
    });
  });
}

/// The size option currently shown in the size dropdown.
String _currentSizeLabel(WidgetTester tester) {
  for (final label in [AppStrings.labelSmall, AppStrings.labelMedium, AppStrings.labelLarge]) {
    if (find.text(label).evaluate().isNotEmpty) return label;
  }
  throw StateError('size dropdown not found');
}
