import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_two_column_grid.dart';
import '../../domain/entities/asset_detail_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../../domain/repositories/asset_repository.dart';
import '../../domain/usecases/qr_usecases.dart';
import '../providers/asset_detail_provider.dart';
import '../providers/qr_provider.dart';
import '../qr_flows.dart';
import '../widgets/asset_widgets.dart';

/// Full asset page (the web "eye" action).
class AssetDetailPage extends StatelessWidget {
  final int assetId;

  const AssetDetailPage({super.key, required this.assetId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AssetDetailProvider(
        GetAssetDetailUseCase(context.read<AssetRepository>()),
        assetId,
      )..load(),
      child: const _AssetDetailView(),
    );
  }
}

class _AssetDetailView extends StatelessWidget {
  const _AssetDetailView();

  Future<void> _mapQr(BuildContext context, AssetEntity asset) async {
    final provider = context.read<AssetDetailProvider>();
    final mapped = await QrFlows.scanAndMapTo(context, asset);
    if (mapped) await provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetDetailProvider>();
    final detail = provider.detail;

    return Scaffold(
      appBar: AppAppBar(title: detail?.asset.tag ?? AppStrings.assets),
      body: SafeArea(child: _body(context, provider, detail)),
    );
  }

  Widget _body(BuildContext context, AssetDetailProvider provider, AssetDetailEntity? detail) {
    if (detail == null) {
      final error = provider.error;
      if (error != null) {
        return SingleChildScrollView(child: AppErrorView(message: error, onRetry: provider.load));
      }
      return const AppFullScreenLoader();
    }

    final asset = detail.asset;
    final now = DateTime.now();
    final warrantyUntil = asset.warrantyUntil;
    final purchase = asset.purchaseDate;
    final value = asset.purchaseValue;
    final every = asset.checkupEveryDays;
    final remarks = asset.remarks;
    final notes = asset.notes;
    final isMapping = context.select<QrProvider, bool>((p) => p.isWorking);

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
          _QrCard(
            code: asset.qrCode,
            isMapping: isMapping,
            onMap: () => _mapQr(context, asset),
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
          if (remarks != null && remarks.isNotEmpty) ...[
            AppGap.h16,
            _RemarksCard(text: remarks),
          ],
          if (notes != null && notes.isNotEmpty) ...[
            AppGap.h16,
            _HistoryCard(
              title: AppStrings.notes,
              child: Text(notes, style: AppTextStyles.body),
            ),
          ],
          AppGap.h16,
          _HistoryCard(
            title: AppStrings.assignmentHistory,
            emptyText: detail.assignments.isEmpty ? AppStrings.noAssignments : null,
            child: Column(
              children: [
                for (final a in detail.assignments)
                  _HistoryRow(
                    title: a.staffName,
                    lines: [
                      '${formatMediumDate(a.assignedOn)} → '
                          '${a.returnedOn == null ? AppStrings.notAvailable : formatMediumDate(a.returnedOn!)}',
                      '${formatElapsed(a.assignedOn, a.returnedOn ?? now)}'
                          '${a.isCurrent ? ' (${AppStrings.current})' : ''}',
                    ],
                  ),
              ],
            ),
          ),
          AppGap.h16,
          _HistoryCard(
            title: AppStrings.repairHistory,
            icon: '🔧',
            emptyText: detail.repairs.isEmpty ? AppStrings.noRepairs : null,
            child: Column(
              children: [
                for (final r in detail.repairs)
                  _HistoryRow(
                    title: r.issue,
                    trailing: r.status,
                    lines: [
                      [
                        formatMediumDate(r.date),
                        if (r.cost != null) formatInrCompact(r.cost!),
                        if (r.vendor != null) r.vendor!,
                      ].join('  ·  '),
                      if (r.notes != null && r.notes!.isNotEmpty) r.notes!,
                    ],
                  ),
              ],
            ),
          ),
          AppGap.h16,
          _HistoryCard(
            title: AppStrings.checkupHistory,
            icon: '🔍',
            emptyText: detail.checkups.isEmpty ? AppStrings.noCheckups : null,
            child: Column(
              children: [
                for (final c in detail.checkups)
                  _HistoryRow(
                    title: c.condition,
                    trailing: formatMediumDate(c.date),
                    lines: [
                      c.checkedBy,
                      if (c.remarks != null && c.remarks!.isNotEmpty) c.remarks!,
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mapped QR (small code image) or "No QR mapped · Map a QR code →".
class _QrCard extends StatelessWidget {
  static const double _qrSize = 84;

  final String? code;
  final bool isMapping;
  final VoidCallback onMap;

  const _QrCard({required this.code, required this.isMapping, required this.onMap});

  @override
  Widget build(BuildContext context) {
    final mapped = code;

    return AppCard(
      child: Row(
        children: [
          if (mapped != null)
            QrImageView(data: mapped, size: _qrSize, padding: EdgeInsets.zero)
          else
            const Text('🏷️', style: TextStyle(fontSize: AppSizes.emojiMedium)),
          AppGap.w16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mapped == null ? AppStrings.noQrMapped : AppStrings.qrMapped,
                  style: AppTextStyles.bodyMuted,
                ),
                AppGap.h4,
                if (mapped != null)
                  Text(mapped, style: AppTextStyles.sectionTitle)
                else if (isMapping)
                  const AppLoader(size: 20)
                else
                  InkWell(
                    onTap: onMap,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text('${AppStrings.mapQrCode} →', style: AppTextStyles.linkAction),
                    ),
                  ),
              ],
            ),
          ),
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

class _HistoryCard extends StatelessWidget {
  final String title;
  final String? icon;
  final String? emptyText;
  final Widget child;

  const _HistoryCard({required this.title, required this.child, this.icon, this.emptyText});

  @override
  Widget build(BuildContext context) {
    final empty = emptyText;
    final emoji = icon;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji == null ? title : '$emoji $title', style: AppTextStyles.sectionTitle),
          AppGap.h12,
          if (empty != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(child: Text(empty, style: AppTextStyles.bodyMuted)),
            )
          else
            child,
        ],
      ),
    );
  }
}

/// One history entry: bold title, optional right label, muted lines.
class _HistoryRow extends StatelessWidget {
  final String title;
  final String? trailing;
  final List<String> lines;

  const _HistoryRow({required this.title, required this.lines, this.trailing});

  @override
  Widget build(BuildContext context) {
    final end = trailing;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: AppTextStyles.bodyStrong)),
              if (end != null) ...[
                AppGap.w8,
                Text(end, style: AppTextStyles.bodyMuted),
              ],
            ],
          ),
          for (final line in lines) ...[
            AppGap.h4,
            Text(line, style: AppTextStyles.taskMeta),
          ],
        ],
      ),
    );
  }
}
