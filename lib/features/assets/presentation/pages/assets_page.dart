import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_sample_data_banner.dart';
import '../../../../core/widgets/app_two_column_grid.dart';
import '../../domain/entities/asset_summary_entity.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../providers/asset_dashboard_provider.dart';
import '../providers/asset_list_provider.dart';
import '../widgets/asset_list_section.dart';
import '../widgets/asset_widgets.dart';
import '../../domain/entities/asset_entity.dart';
import '../widgets/my_assets_widgets.dart';
import 'asset_detail_page.dart';

/// Assets tab: overview numbers and charts, My Assets, then (admins only)
/// All Assets with search and filters.
class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  static const int _topTypes = 8;

  /// The admin / staff view the data was last loaded for. The login role
  /// may arrive after the page opens, so when it changes the page loads
  /// again for the right view (see [build]).
  bool? _loadedForAdmin;

  void _loadFor(bool isAdmin) {
    final provider = context.read<AssetDashboardProvider>();
    provider.load(silent: provider.hasLoaded, withSummary: isAdmin);
    if (isAdmin) context.read<AssetListProvider>().load();
  }

  /// Staff see only their own assets. The company overview and All Assets
  /// (`GET /api/assets`, admin only) are for admins.
  bool get _isAdmin => context.read<HomeProvider>().isAdmin;

  Future<void> _loadDashboard() => context.read<AssetDashboardProvider>().load(withSummary: _isAdmin);

  Future<void> _refresh() => Future.wait([
        _loadDashboard(),
        if (_isAdmin) context.read<AssetListProvider>().load(),
      ]);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetDashboardProvider>();
    final isAdmin = context.select<HomeProvider, bool>((h) => h.isAdmin);
    if (_loadedForAdmin != isAdmin) {
      _loadedForAdmin = isAdmin;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadFor(isAdmin);
      });
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          Row(
            children: [
              const Text('📦', style: TextStyle(fontSize: AppSizes.iconSize + 4)),
              AppGap.w8,
              Flexible(
                child: Text(
                  isAdmin ? AppStrings.assetManagement : AppStrings.myAssets,
                  style: AppTextStyles.pageTitle,
                ),
              ),
            ],
          ),
          if (!isAdmin) ...[
            AppGap.h4,
            const Text(AppStrings.myAssetsSubtitle, style: AppTextStyles.bodyMuted),
          ],
          if (AppConfig.useAssetSampleData) ...[
            AppGap.h12,
            const AppSampleDataBanner(message: AppStrings.assetSampleBanner),
          ],
          AppGap.h16,
          ..._content(provider, isAdmin: isAdmin),
        ],
      ),
    );
  }

  List<Widget> _content(AssetDashboardProvider provider, {required bool isAdmin}) {
    if (!provider.hasLoaded) {
      final error = provider.error;
      return [
        if (error != null)
          AppErrorView(message: error, onRetry: _loadDashboard)
        else
          const MyAssetsSkeleton(),
      ];
    }

    // Staff: only their own assets (no company-wide numbers).
    if (!isAdmin) return _myAssets(provider.myAssets);

    final summary = provider.summary;
    return [
      if (summary != null)
        ..._summarySection(summary)
      else
        _SummaryUnavailableCard(
          message: provider.summaryError ?? AppStrings.unknowError,
          onRetry: _loadDashboard,
        ),
      AppGap.h16,
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(AppStrings.myAssets, style: AppTextStyles.sectionTitle),
            AppGap.h12,
            if (provider.myAssets.isEmpty)
              const AppEmptyView(icon: Icons.inventory_2_outlined, message: AppStrings.noAssetsAssigned)
            else
              for (final asset in provider.myAssets) _myAssetCard(asset),
          ],
        ),
      ),
      // All Assets (with the owner filter) is for admins only: the API
      // (`GET /api/assets`) answers "admin only" for staff.
      AppGap.h16,
      AssetListSection(
        showOwnerFilter: true,
        onOpen: (asset) => AssetDetailPage.open(context, asset.id),
      ),
    ];
  }

  /// Staff view: a summary of my assets, then one card per asset.
  List<Widget> _myAssets(List<AssetEntity> assets) {
    if (assets.isEmpty) return const [MyAssetsEmpty()];
    return [
      MyAssetsSummary(assets: assets),
      AppGap.h16,
      for (final asset in assets) _myAssetCard(asset),
    ];
  }

  Widget _myAssetCard(AssetEntity asset) => MyAssetCard(
        key: ValueKey(asset.id),
        asset: asset,
        onTap: () => AssetDetailPage.open(context, asset.id),
      );

  List<Widget> _summarySection(AssetSummaryEntity summary) {
    final types = summary.byType.take(_topTypes).toList();
    final statusCount = summary.byStatus.values.where((v) => v > 0).length;

    return [
      AppTwoColumnGrid(
        children: [
          AssetStatCard(
            label: AppStrings.totalAssets,
            value: '${summary.totalAssets}',
            valueColor: AppColors.dark,
            dotColor: AppColors.present,
            caption: AppStrings.activeCount(summary.activeAssets),
          ),
          AssetStatCard(
            label: AppStrings.activeValue,
            value: formatInrCompact(summary.activeValue),
            valueColor: AppColors.valueGreen,
            dotColor: AppColors.valueGreen,
            caption: AppStrings.acrossAllCategories,
          ),
          AssetStatCard(
            label: AppStrings.inRepair,
            value: '${summary.inRepair}',
            valueColor: AppColors.amber,
            dotColor: AppColors.amber,
            caption: AppStrings.repairCosts(formatInrCompact(summary.repairCost)),
          ),
          AssetStatCard(
            label: AppStrings.warrantyAlerts,
            value: '${summary.expiredWarranties}',
            valueColor: AppColors.absent,
            dotColor: AppColors.absent,
            caption: AppStrings.expiredWarranties,
          ),
        ],
      ),
      AppGap.h16,
      AssetChartCard(
        title: AppStrings.assetsByType,
        chip: AppStrings.topN(types.length),
        child: AssetsByTypeChart(data: types),
      ),
      AppGap.h16,
      AssetChartCard(
        title: AppStrings.statusBreakdown,
        chip: AppStrings.statusCount(statusCount),
        child: StatusBreakdownChart(data: summary.byStatus),
      ),
    ];
  }

}

/// Shown instead of the dashboard numbers and charts when they cannot be
/// loaded; My Assets is still shown below it.
class _SummaryUnavailableCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SummaryUnavailableCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.insights_outlined, color: AppColors.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(AppStrings.assetOverview, style: AppTextStyles.sectionTitle),
                AppGap.h4,
                Text(message, style: AppTextStyles.bodyMuted),
                AppGap.h4,
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: const Text(AppStrings.retry, style: AppTextStyles.linkAction),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
