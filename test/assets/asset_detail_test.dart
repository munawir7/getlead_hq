import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:provider/provider.dart';

class _Repo implements AssetRepository {
  final AssetEntity asset;

  _Repo(this.asset);

  @override
  Future<List<AssetEntity>> getMyAssets() async => [asset];

  @override
  Future<AssetDetailEntity> getAssetDetail(int id) async => AssetDetailEntity(asset: asset);
}

DateTime _inDays(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).add(Duration(days: days));
}

Future<void> _open(WidgetTester tester, AssetEntity asset) async {
  tester.view.physicalSize = const Size(360, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Provider<AssetRepository>(
      create: (_) => _Repo(asset),
      child: const MaterialApp(home: AssetDetailPage(assetId: 1)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('overdue checkup and ending warranty are flagged at the top', (tester) async {
    await _open(
      tester,
      AssetEntity(
        id: 1,
        tag: 'GL-LAP-0001',
        name: 'Test Laptop',
        type: 'laptop',
        status: AssetStatus.active,
        nextCheckup: _inDays(-10),
        warrantyUntil: _inDays(20),
      ),
    );

    expect(find.text(AppStrings.checkupOverdue(10)), findsOneWidget);
    expect(find.text(AppStrings.warrantyEndsIn(20)), findsOneWidget);
    // Most urgent (overdue) first.
    expect(
      tester.getTopLeft(find.text(AppStrings.checkupOverdue(10))).dy,
      lessThan(tester.getTopLeft(find.text(AppStrings.warrantyEndsIn(20))).dy),
    );
  });

  testWidgets('nothing to flag: no alert banners', (tester) async {
    await _open(
      tester,
      AssetEntity(
        id: 1,
        tag: 'GL-LAP-0001',
        name: 'Test Laptop',
        type: 'laptop',
        status: AssetStatus.active,
        nextCheckup: _inDays(40),
        warrantyUntil: _inDays(400),
      ),
    );

    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    expect(find.byIcon(Icons.schedule_rounded), findsNothing);
  });

  testWidgets('empty fields and empty sections are left out', (tester) async {
    await _open(
      tester,
      const AssetEntity(
        id: 1,
        tag: 'GL-MOB-0002',
        name: 'Test Phone',
        type: 'mobile',
        status: AssetStatus.active,
        brand: 'TestBrand',
      ),
    );

    expect(find.text(AppStrings.sectionDevice), findsOneWidget);
    expect(find.text('TestBrand'), findsOneWidget);
    expect(find.text(AppStrings.model), findsNothing); // no model
    expect(find.text(AppStrings.sectionPurchase), findsNothing);
    expect(find.text(AppStrings.sectionMaintenance), findsNothing);
    expect(find.text(AppStrings.notAvailable), findsNothing); // no "—" rows
  });

  testWidgets('serial number can be copied', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await _open(
      tester,
      const AssetEntity(
        id: 1,
        tag: 'GL-LAP-0001',
        name: 'Test Laptop',
        type: 'laptop',
        status: AssetStatus.active,
        serialNumber: 'SN-TEST-123',
      ),
    );

    await tester.tap(find.byTooltip(AppStrings.copyValue(AppStrings.serialNumber)));
    await tester.pump();
    expect(copied, 'SN-TEST-123');
    expect(find.text(AppStrings.copied(AppStrings.serialNumber)), findsOneWidget);
  });
}
