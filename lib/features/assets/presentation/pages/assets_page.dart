import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_sample_data_banner.dart';
import '../../../../core/widgets/app_two_column_grid.dart';
import '../providers/asset_dashboard_provider.dart';
import '../widgets/asset_widgets.dart';
import '../qr_flows.dart';
import 'asset_list_page.dart';
import 'map_qr_page.dart';
import 'qr_labels_page.dart';

/// Assets tab: the Asset Management dashboard.
class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  static const int _topTypes = 8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AssetDashboardProvider>();
      provider.load(silent: provider.hasLoaded);
    });
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _scan() async {
    await QrFlows.scanAndOpen(context);
    // A label may have been mapped; keep My Assets fresh.
    if (mounted) context.read<AssetDashboardProvider>().load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetDashboardProvider>();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          const Row(
            children: [
              Text('📦', style: TextStyle(fontSize: AppSizes.iconSize + 4)),
              AppGap.w8,
              Flexible(child: Text(AppStrings.assetManagement, style: AppTextStyles.pageTitle)),
            ],
          ),
          AppGap.h12,
          AppButton(
            label: AppStrings.scanQr,
            trailingIcon: Icons.qr_code_scanner,
            backgroundColor: AppColors.primary,
            onPressed: _scan,
          ),
          AppGap.h12,
          Row(
            children: [
              Expanded(
                child: _QuickLink(
                  icon: Icons.list_alt_outlined,
                  label: AppStrings.viewAll,
                  onTap: () => _open(const AssetListPage()),
                ),
              ),
              AppGap.w8,
              Expanded(
                child: _QuickLink(
                  icon: Icons.qr_code_2,
                  label: AppStrings.qrLabels,
                  onTap: () => _open(const QrLabelsPage()),
                ),
              ),
              AppGap.w8,
              Expanded(
                child: _QuickLink(
                  icon: Icons.link,
                  label: AppStrings.mapQr,
                  onTap: () => _open(const MapQrPage()),
                ),
              ),
            ],
          ),
          if (AppConfig.useAssetSampleData) ...[
            AppGap.h12,
            const AppSampleDataBanner(message: AppStrings.assetSampleBanner),
          ],
          AppGap.h16,
          ..._content(provider),
        ],
      ),
    );
  }

  List<Widget> _content(AssetDashboardProvider provider) {
    final summary = provider.summary;
    if (summary == null) {
      final error = provider.error;
      return [
        if (error != null)
          AppErrorView(message: error, onRetry: provider.load)
        else
          const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: AppFullScreenLoader()),
      ];
    }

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
              for (final asset in provider.myAssets)
                AssetCard(asset: asset, onTap: () => QrFlows.openAsset(context, asset.id)),
          ],
        ),
      ),
    ];
  }
}

/// Small outlined tile with an icon above the label, three in a row.
class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickLink({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: AppSizes.iconSize),
              AppGap.h6,
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.rowTitle.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
