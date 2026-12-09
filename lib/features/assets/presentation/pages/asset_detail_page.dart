import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/currency_helper.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_detail_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';
import 'package:provider/provider.dart';

/// Full asset page (the web "eye" action).
class AssetDetailPage extends StatelessWidget {
  final int assetId;

  const AssetDetailPage({super.key, required this.assetId});

  /// Opens the details of asset [assetId].
  static Future<void> open(BuildContext context, int assetId) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AssetDetailPage(assetId: assetId)));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          AssetDetailProvider(GetAssetDetailUseCase(context.read<AssetRepository>()), assetId)
            ..load(),
      child: const _AssetDetailView(),
    );
  }
}

class _AssetDetailView extends StatelessWidget {
  const _AssetDetailView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetDetailProvider>();
    final detail = provider.detail;

    return Scaffold(
      // Assets keep their own look (no change requested there).
      appBar: AppAppBar(
        title: detail?.asset.tag ?? AppStrings.assets,
        backgroundColor: null,
        boldTitle: false,
      ),
      body: SafeArea(child: _body(context, provider, detail)),
    );
  }

  Widget _body(BuildContext context, AssetDetailProvider provider, AssetDetailEntity? detail) {
    if (detail == null) {
      final error = provider.error;
      if (error != null) {
        return SingleChildScrollView(
          child: AppErrorView(message: error, onRetry: provider.load),
        );
      }
      return const SingleChildScrollView(
        padding: EdgeInsets.all(AppSizes.pagePadding),
        child: AppListSkeleton(cards: 3, rows: 2),
      );
    }

    final asset = detail.asset;
    final now = DateTime.now();
    final warrantyUntil = asset.warrantyUntil;
    final purchase = asset.purchaseDate;
    final value = asset.purchaseValue;
    final every = asset.checkupEveryDays;
    final remarks = asset.remarks;
    final notes = asset.notes;

    String date(DateTime? d) => d == null ? '' : formatMediumDate(d);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          Text('${asset.tag} — ${asset.name}', style: AppTextStyles.question),
          AppGap.h12,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AssetTypePill(type: asset.type),
              AssetStatusBadge(status: asset.status),
              if (warrantyUntil != null)
                asset.isWarrantyExpired(now)
                    ? const AppBadge(
                        label: AppStrings.warrantyExpired,
                        background: AppColors.overdueBg,
                        border: AppColors.overdueBorder,
                        textColor: AppColors.overdueText,
                      )
                    : const AppBadge(
                        label: AppStrings.warrantyActive,
                        background: AppColors.completedBg,
                        border: AppColors.completedBorder,
                        textColor: AppColors.completedText,
                      ),
            ],
          ),
          AppGap.h16,
          AppTwoColumnGrid(
            children: [
              _InfoTile(label: AppStrings.brand, value: asset.brand),
              _InfoTile(label: AppStrings.model, value: asset.model),
              _InfoTile(label: AppStrings.serialShort, value: asset.serialNumber),
              _InfoTile(label: AppStrings.assignedTo, value: asset.ownerName),
              _InfoTile(label: AppStrings.purchaseDate, value: date(purchase)),
              _InfoTile(
                label: AppStrings.purchasePrice,
                value: value == null ? null : formatInrCompact(value),
              ),
              _InfoTile(label: AppStrings.vendor, value: asset.vendor),
              _InfoTile(
                label: AppStrings.age,
                value: purchase == null ? null : AppStrings.oldAge(formatElapsed(purchase, now)),
              ),
              _InfoTile(label: AppStrings.warrantyExpiry, value: date(warrantyUntil)),
              _InfoTile(label: AppStrings.lastCheckup, value: date(asset.lastCheckup)),
              _InfoTile(label: AppStrings.nextCheckup, value: date(asset.nextCheckup)),
              _InfoTile(
                label: AppStrings.checkupEvery,
                value: every == null ? null : AppStrings.everyDays(every),
              ),
            ],
          ),
          if (remarks != null && remarks.isNotEmpty) ...[AppGap.h16, _RemarksCard(text: remarks)],
          // Repair, checkup and assignment history are not shown on mobile
          // (agreed 4 Dec 2026); staff see them on the web if needed.
          if (notes != null && notes.isNotEmpty) ...[
            AppGap.h16,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppStrings.notes, style: AppTextStyles.sectionTitle),
                  AppGap.h12,
                  Text(notes, style: AppTextStyles.body),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bordered tile: small caps label, bold value ("BRAND  CANON").
class _InfoTile extends StatelessWidget {
  final String label;
  final String? value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = value?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.tileLabel),
          AppGap.h6,
          Text(text.isEmpty ? AppStrings.notAvailable : text, style: AppTextStyles.tileValue),
        ],
      ),
    );
  }
}

/// White card with an amber bar on the left, like the web "Remarks" box.
class _RemarksCard extends StatelessWidget {
  final String text;

  const _RemarksCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.sectionCardRadius),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.amber),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.sectionCardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('⚠️ ${AppStrings.remarks}', style: AppTextStyles.sectionTitle),
                    AppGap.h12,
                    Text(text, style: AppTextStyles.body),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
