import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_filter_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../domain/entities/asset_entity.dart';
import '../providers/asset_list_provider.dart';
import '../qr_flows.dart';
import '../widgets/asset_widgets.dart';

/// "View All": search, filters and the asset list with load-more paging.
///
/// With [pickMode] the same screen is used to choose an asset (for QR
/// mapping): tapping an asset returns it instead of opening it.
class AssetListPage extends StatefulWidget {
  final bool pickMode;

  const AssetListPage({super.key, this.pickMode = false});

  @override
  State<AssetListPage> createState() => _AssetListPageState();
}

class _AssetListPageState extends State<AssetListPage> {
  static const Duration _searchDelay = Duration(milliseconds: 400);
  static const double _loadMoreThreshold = 300;

  final _scrollController = ScrollController();
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssetListProvider>().load();
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<AssetListProvider>().loadMore();
    }
  }

  /// Waits until the user stops typing before searching.
  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () {
      if (mounted) context.read<AssetListProvider>().search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetListProvider>();
    final read = context.read<AssetListProvider>();
    final filter = provider.filter;

    return Scaffold(
      appBar: AppAppBar(title: widget.pickMode ? AppStrings.chooseAsset : AppStrings.assets),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding, AppSizes.pagePadding / 2, AppSizes.pagePadding, 0),
              child: Column(
                children: [
                  AppSearchField(hintText: AppStrings.searchAssets, onChanged: _onSearchChanged),
                  AppGap.h12,
                  Row(
                    children: [
                      Expanded(
                        child: AppFilterDropdown<String>(
                          allLabel: AppStrings.allTypes,
                          value: filter.type,
                          options: {for (final t in provider.options.types) t: t},
                          onChanged: read.setType,
                        ),
                      ),
                      AppGap.w8,
                      Expanded(
                        child: AppFilterDropdown<AssetStatus>(
                          allLabel: AppStrings.allStatus,
                          value: filter.status,
                          options: {for (final s in AssetStatus.values) s: s.label},
                          onChanged: read.setStatus,
                        ),
                      ),
                    ],
                  ),
                  AppGap.h8,
                  Row(
                    children: [
                      Expanded(
                        child: AppFilterDropdown<String>(
                          allLabel: AppStrings.allOwners,
                          value: filter.owner,
                          options: {for (final o in provider.options.owners) o: o},
                          onChanged: read.setOwner,
                        ),
                      ),
                      if (provider.hasDropdownFilters) ...[
                        AppGap.w8,
                        TextButton(
                          onPressed: read.clearFilters,
                          child: const Text(AppStrings.clear, style: AppTextStyles.linkAction),
                        ),
                      ],
                    ],
                  ),
                  AppGap.h12,
                ],
              ),
            ),
            Expanded(child: _buildList(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(AssetListProvider provider) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const AppFullScreenLoader();
    }
    final error = provider.error;
    if (error != null && provider.items.isEmpty) {
      return SingleChildScrollView(child: AppErrorView(message: error, onRetry: provider.load));
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.load,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding, 0, AppSizes.pagePadding, AppSizes.pagePadding),
        itemCount: provider.items.length + 1,
        itemBuilder: (context, index) {
          if (index == provider.items.length) return _footer(provider);
          final asset = provider.items[index];
          return AssetCard(
            key: ValueKey(asset.id),
            asset: asset,
            onTap: () => widget.pickMode
                ? Navigator.of(context).pop(asset)
                : QrFlows.openAsset(context, asset.id),
          );
        },
      ),
    );
  }

  Widget _footer(AssetListProvider provider) {
    if (provider.items.isEmpty) {
      return const AppEmptyView(icon: Icons.search_off, message: AppStrings.noAssetsFound);
    }
    final loadMoreError = provider.loadMoreError;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          if (provider.isLoadingMore)
            const AppLoader()
          else if (loadMoreError != null)
            AppErrorView(message: loadMoreError, onRetry: provider.loadMore),
          AppGap.h8,
          Text(
            AppStrings.showingRange(provider.items.length, provider.total),
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}
