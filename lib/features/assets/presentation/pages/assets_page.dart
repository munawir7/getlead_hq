import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:getlead_hq/features/assets/presentation/providers/my_assets_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:getlead_hq/features/home/presentation/home_tab_reselect.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:provider/provider.dart';

/// Assets tab: only the assets assigned to the logged-in staff member.
/// (Company-wide lists and numbers are on the web.)
class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> with HomeTabReselect {
  @override
  int get homeTab => HomeProvider.assetsTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<MyAssetsProvider>();
      provider.load(silent: provider.hasLoaded);
    });
  }

  @override
  Future<String?> refreshTab() async {
    final provider = context.read<MyAssetsProvider>();
    await provider.load(silent: true);
    // Before the first load, the error view on the page shows the reason.
    return provider.refreshError;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyAssetsProvider>();

    return RefreshIndicator(
      key: refreshKey,
      color: AppColors.primary,
      onRefresh: handleRefresh,
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          const Row(
            children: [
              Text('📦', style: TextStyle(fontSize: AppSizes.iconSize + 4)),
              AppGap.w8,
              Flexible(child: Text(AppStrings.myAssets, style: AppTextStyles.pageTitle)),
            ],
          ),
          AppGap.h4,
          const Text(AppStrings.myAssetsSubtitle, style: AppTextStyles.bodyMuted),
          AppGap.h16,
          ..._content(provider),
        ],
      ),
    );
  }

  List<Widget> _content(MyAssetsProvider provider) {
    if (!provider.hasLoaded) {
      final error = provider.error;
      if (error != null) return [AppErrorView(message: error, onRetry: provider.load)];
      return const [MyAssetsSkeleton()];
    }

    final assets = provider.assets;
    if (assets.isEmpty) return const [MyAssetsEmpty()];
    return [
      MyAssetsSummary(summary: provider.summary),
      AppGap.h16,
      for (final asset in assets)
        MyAssetCard(
          key: ValueKey(asset.id),
          asset: asset,
          onTap: () => AssetDetailPage.open(context, asset.id),
        ),
    ];
  }
}
