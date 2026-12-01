import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_filter_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../domain/entities/asset_entity.dart';
import '../providers/asset_list_provider.dart';
import 'asset_widgets.dart';

/// Search box and filter dropdowns for the asset list.
///
/// The owner filter ("All Owners") is for admins only; staff see type and
/// status.
class AssetListFilters extends StatefulWidget {
  final bool showOwnerFilter;

  const AssetListFilters({super.key, required this.showOwnerFilter});

  @override
  State<AssetListFilters> createState() => _AssetListFiltersState();
}

class _AssetListFiltersState extends State<AssetListFilters> {
  static const Duration _searchDelay = Duration(milliseconds: 400);
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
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

    final clear = provider.hasDropdownFilters
        ? TextButton(
            onPressed: read.clearFilters,
            child: const Text(AppStrings.clear, style: AppTextStyles.linkAction),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
        if (widget.showOwnerFilter) ...[
          AppGap.h8,
          Row(
            children: [
              Expanded(
                child: AppFilterDropdown<String>(
                  allLabel: AppStrings.allOwners,
                  value: filter.owner,
                  options: provider.options.owners,
                  onChanged: read.setOwner,
                ),
              ),
              if (clear != null) ...[AppGap.w8, clear],
            ],
          ),
        ] else if (clear != null)
          Align(alignment: Alignment.centerRight, child: clear),
      ],
    );
  }
}

/// "All Assets" card on the Assets page: filters, the asset cards and a
/// Load more button (the list sits inside the page's own scroll, so it
/// loads more on a tap instead of on scroll).
class AssetListSection extends StatelessWidget {
  final bool showOwnerFilter;
  final ValueChanged<AssetEntity> onOpen;

  const AssetListSection({super.key, required this.showOwnerFilter, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetListProvider>();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(AppStrings.allAssets, style: AppTextStyles.sectionTitle),
          AppGap.h12,
          AssetListFilters(showOwnerFilter: showOwnerFilter),
          AppGap.h12,
          ..._body(provider),
        ],
      ),
    );
  }

  List<Widget> _body(AssetListProvider provider) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const [AppListSkeleton(cards: 4)];
    }
    final error = provider.error;
    if (error != null && provider.items.isEmpty) {
      return [AppErrorView(message: error, onRetry: provider.load)];
    }
    if (provider.items.isEmpty) {
      return const [AppEmptyView(icon: Icons.search_off, message: AppStrings.noAssetsFound)];
    }

    final loadMoreError = provider.loadMoreError;
    final hasMore = provider.items.length < provider.total;
    return [
      for (final asset in provider.items)
        AssetCard(key: ValueKey(asset.id), asset: asset, onTap: () => onOpen(asset)),
      AppGap.h8,
      if (provider.isLoadingMore)
        const AppLoader()
      else if (loadMoreError != null)
        AppErrorView(message: loadMoreError, onRetry: provider.loadMore)
      else if (hasMore)
        AppSecondaryButton(label: AppStrings.loadMore, leadingIcon: Icons.expand_more, onPressed: provider.loadMore),
      AppGap.h8,
      Text(
        AppStrings.showingRange(provider.items.length, provider.total),
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMuted,
      ),
    ];
  }
}
