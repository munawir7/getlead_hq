import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/assets/data/datasources/asset_sample_datasource.dart';
import 'package:getlead_hq/features/assets/data/repositories/asset_repository_impl.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/pages/assets_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/my_assets_provider.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:provider/provider.dart';

const _storage = TokenStorage(FlutterSecureStorage());

/// Counts how often My Assets is asked for; can fail or answer slowly.
class _CountingDatasource extends AssetSampleDatasource {
  int loads = 0;
  bool fail = false;
  Duration delay = Duration.zero;

  _CountingDatasource() : super(_storage);

  @override
  Future<List<AssetEntity>> getMyAssets() async {
    loads++;
    await Future<void>.delayed(delay);
    if (fail) throw const AppException(AppStrings.noInternet);
    return const [];
  }
}

Future<(HomeProvider, _CountingDatasource)> _pumpAssets(WidgetTester tester) async {
  FlutterSecureStorage.setMockInitialValues({'staff_name': 'Test User'});
  final datasource = _CountingDatasource();
  final repo = AssetRepositoryImpl(datasource);
  final home = HomeProvider(_storage)..changeTab(HomeProvider.assetsTab);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: home),
        Provider<AssetRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => MyAssetsProvider(GetMyAssetsUseCase(repo))),
      ],
      child: const MaterialApp(home: Scaffold(body: AssetsPage())),
    ),
  );
  await tester.pumpAndSettle();
  return (home, datasource);
}

void main() {
  test('tapping the open tab counts as a refresh; another tab just opens', () {
    final home = HomeProvider(_storage);

    home.changeTab(HomeProvider.staffTab); // open Staff
    expect(home.currentIndex, HomeProvider.staffTab);
    expect(home.reselectCount(HomeProvider.staffTab), 0);

    home.changeTab(HomeProvider.staffTab); // tap Staff again
    home.changeTab(HomeProvider.staffTab);
    expect(home.reselectCount(HomeProvider.staffTab), 2);
    expect(home.reselectCount(HomeProvider.myTasksTab), 0);

    home.changeTab(HomeProvider.myTasksTab); // a different tab: no refresh count
    expect(home.currentIndex, HomeProvider.myTasksTab);
    expect(home.reselectCount(HomeProvider.myTasksTab), 0);
  });

  testWidgets('tapping Assets again while on Assets reloads it', (tester) async {
    final (home, datasource) = await _pumpAssets(tester);
    expect(datasource.loads, 1); // opening the tab

    home.changeTab(HomeProvider.assetsTab); // tap the Assets tab again
    await tester.pumpAndSettle();
    expect(datasource.loads, 2);
    expect(find.text(AppStrings.noInternet), findsNothing); // it worked: no message
  });

  testWidgets('a failed refresh keeps the old data and says why', (tester) async {
    final (home, datasource) = await _pumpAssets(tester);
    expect(find.text(AppStrings.noAssetsAssigned), findsOneWidget);

    datasource.fail = true;
    home.changeTab(HomeProvider.assetsTab);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.noAssetsAssigned), findsOneWidget); // old data stays
    expect(find.text(AppStrings.noInternet), findsOneWidget); // red message with the reason
  });

  testWidgets('tapping again during a refresh does not start another one', (tester) async {
    final (home, datasource) = await _pumpAssets(tester);
    datasource.delay = const Duration(seconds: 2);

    home.changeTab(HomeProvider.assetsTab);
    await tester.pump(const Duration(milliseconds: 500));
    home.changeTab(HomeProvider.assetsTab); // impatient second tap
    await tester.pump(const Duration(milliseconds: 500));
    home.changeTab(HomeProvider.assetsTab);
    await tester.pumpAndSettle();

    expect(datasource.loads, 2); // the first load + one refresh
  });
}
