import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/currency_helper.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_detail_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/repositories/asset_repository.dart';
import 'package:getlead_hq/features/assets/domain/usecases/asset_usecases.dart';
import 'package:getlead_hq/features/assets/presentation/providers/asset_detail_provider.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/my_assets_widgets.dart';
import 'package:provider/provider.dart';

/// Full asset page (the web "eye" action), laid out like an asset record:
/// a header (type icon, name, tag, badges), what needs attention (overdue
/// checkup, warranty), remarks, then Device, Assignment, Purchase &
/// warranty, Maintenance and Notes sections. Empty fields are left out.
class AssetDetailPage extends StatelessWidget {
  final int assetId;

  const AssetDetailPage({super.key, required this.assetId});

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
      appBar: const AppAppBar(title: AppStrings.assetDetailsTitle),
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
    final purchase = asset.purchaseDate;
    final value = asset.purchaseValue;
    final every = asset.checkupEveryDays;
    final remarks = asset.remarks?.trim() ?? '';
    final notes = asset.notes?.trim() ?? '';
    final alerts = _alertsFor(asset, now);
    final nextCheckup = asset.nextCheckup;
    final checkupOverdue = nextCheckup != null && _daysUntil(nextCheckup, now) < 0;

    String? date(DateTime? d) => d == null ? null : formatMediumDate(d);

    // Repair, checkup and assignment history are not shown on mobile
    // (agreed 4 Dec 2026); staff see them on the web if needed.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          _Header(asset: asset, now: now),
          for (final alert in alerts) ...[AppGap.h12, _AlertBanner(alert: alert)],
          if (remarks.isNotEmpty) ...[AppGap.h12, _RemarksCard(text: remarks)],
          _Section(
            title: AppStrings.sectionDevice,
            icon: Icons.devices_other_rounded,
            rows: [
              _Row(AppStrings.assetTag, asset.tag, copyable: true),
              _Row(AppStrings.brand, asset.brand),
              _Row(AppStrings.model, asset.model),
              _Row(AppStrings.serialNumber, asset.serialNumber, copyable: true),
            ],
          ),
          _Section(
            title: AppStrings.sectionAssignment,
            icon: Icons.person_outline_rounded,
            rows: [
              _Row(AppStrings.assetAssignedTo, asset.ownerName),
              _Row(AppStrings.assignedSinceLabel, date(asset.assignedAt)),
            ],
          ),
          _Section(
            title: AppStrings.sectionPurchase,
            icon: Icons.receipt_long_outlined,
            rows: [
              _Row(AppStrings.purchaseDate, date(purchase)),
              _Row(
                AppStrings.age,
                purchase == null ? null : AppStrings.oldAge(formatElapsed(purchase, now)),
              ),
              _Row(AppStrings.assetPurchasePrice, value == null ? null : formatInr(value)),
              _Row(AppStrings.vendor, asset.vendor),
              _Row(
                AppStrings.warrantyUntil,
                date(asset.warrantyUntil),
                isAlert: asset.isWarrantyExpired(now),
              ),
            ],
          ),
          _Section(
            title: AppStrings.sectionMaintenance,
            icon: Icons.build_circle_outlined,
            rows: [
              _Row(AppStrings.lastCheckup, date(asset.lastCheckup)),
              _Row(AppStrings.assetNextCheckup, date(nextCheckup), isAlert: checkupOverdue),
              _Row(
                AppStrings.assetCheckupEvery,
                every == null ? null : AppStrings.everyDays(every),
              ),
            ],
          ),
          if (notes.isNotEmpty)
            _Section(
              title: AppStrings.notes,
              icon: Icons.sticky_note_2_outlined,
              child: Text(notes, style: AppTextStyles.body),
            ),
        ],
      ),
    );
  }
}

// ---- Alerts ----

enum _AlertLevel { warning, critical }

class _Alert {
  final _AlertLevel level;
  final String message;

  const _Alert(this.level, this.message);
}

/// Whole days from today to [date] (negative = in the past).
int _daysUntil(DateTime date, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  return day.difference(today).inDays;
}

/// What needs attention: an overdue or near checkup (within a week) and an
/// expired or ending warranty (within a month). Most urgent first.
List<_Alert> _alertsFor(AssetEntity asset, DateTime now) {
  const checkupSoonDays = 7;
  const warrantySoonDays = 30;
  final alerts = <_Alert>[];

  final next = asset.nextCheckup;
  if (next != null) {
    final days = _daysUntil(next, now);
    if (days < 0) {
      alerts.add(_Alert(_AlertLevel.critical, AppStrings.checkupOverdue(-days)));
    } else if (days == 0) {
      alerts.add(const _Alert(_AlertLevel.warning, AppStrings.checkupDueToday));
    } else if (days <= checkupSoonDays) {
      alerts.add(_Alert(_AlertLevel.warning, AppStrings.checkupDueIn(days)));
    }
  }

  final warranty = asset.warrantyUntil;
  if (warranty != null) {
    final days = _daysUntil(warranty, now);
    if (days < 0) {
      alerts.add(const _Alert(_AlertLevel.critical, AppStrings.warrantyHasExpired));
    } else if (days <= warrantySoonDays) {
      alerts.add(_Alert(_AlertLevel.warning, AppStrings.warrantyEndsIn(days)));
    }
  }

  alerts.sort((a, b) => b.level.index.compareTo(a.level.index));
  return alerts;
}

// ---- Widgets ----

/// Type icon, name, tag and the status / type / warranty badges.
class _Header extends StatelessWidget {
  static const double _iconBox = AppSizes.iconBoxLg;

  final AssetEntity asset;
  final DateTime now;

  const _Header({required this.asset, required this.now});

  @override
  Widget build(BuildContext context) {
    final warrantyUntil = asset.warrantyUntil;
    // Same icon and colours as the asset's card in the list.
    final look = assetTypeLook(asset.type);
    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: _iconBox,
                height: _iconBox,
                decoration: BoxDecoration(
                  color: look.background,
                  borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                ),
                child: Icon(look.icon, color: look.color, size: AppSizes.icon2xl),
              ),
              AppGap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(asset.name, style: AppTextStyles.question),
                    AppGap.h4,
                    Text(asset.tag, style: AppTextStyles.bodyMuted),
                  ],
                ),
              ),
            ],
          ),
          AppGap.h12,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AssetStatusBadge(status: asset.status),
              AssetTypePill(type: asset.type),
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
        ],
      ),
    );
  }
}

/// Red (overdue / expired) or amber (coming up) line with an icon.
class _AlertBanner extends StatelessWidget {
  final _Alert alert;

  const _AlertBanner({required this.alert});

  @override
  Widget build(BuildContext context) {
    final critical = alert.level == _AlertLevel.critical;
    final color = critical ? AppColors.overdueText : AppColors.dueTodayText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: critical ? AppColors.overdueBg : AppColors.dueTodayBg,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: critical ? AppColors.overdueBorder : AppColors.dueTodayBorder),
      ),
      child: Row(
        children: [
          Icon(
            critical ? Icons.error_outline_rounded : Icons.schedule_rounded,
            color: color,
            size: AppSizes.iconLg,
          ),
          AppGap.w12,
          Expanded(
            child: Text(alert.message, style: AppTextStyles.bodyStrong.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

/// One label / value line in a section.
class _Row {
  final String label;
  final String? value;

  /// Shows a copy button (tag, serial number: often read out to support).
  final bool copyable;

  /// Value in red (an overdue checkup, an expired warranty).
  final bool isAlert;

  const _Row(this.label, this.value, {this.copyable = false, this.isAlert = false});

  bool get hasValue => (value?.trim() ?? '').isNotEmpty;
}

/// White card with a title and either label / value rows or [child].
/// Rows without a value are left out, and a section with nothing to show
/// is not shown at all.
class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_Row> rows;
  final Widget? child;

  const _Section({required this.title, required this.icon, this.rows = const [], this.child});

  @override
  Widget build(BuildContext context) {
    final visible = rows.where((r) => r.hasValue).toList();
    final child = this.child;
    if (visible.isEmpty && child == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.gridSpacing),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radius),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s14,
                AppSpacing.s16,
                AppSpacing.s10,
              ),
              child: Row(
                children: [
                  Icon(icon, size: AppSizes.iconMd, color: AppColors.textMuted),
                  AppGap.w8,
                  Expanded(child: Text(title, style: AppTextStyles.bodyStrong)),
                ],
              ),
            ),
            const Divider(height: AppSizes.divider, color: AppColors.border),
            if (child != null)
              Padding(padding: const EdgeInsets.all(AppSpacing.s16), child: child)
            else
              for (final (i, row) in visible.indexed) ...[
                if (i > 0)
                  const Divider(
                    height: AppSizes.divider,
                    indent: AppSpacing.s16,
                    color: AppColors.border,
                  ),
                _RowView(row: row),
              ],
          ],
        ),
      ),
    );
  }
}

class _RowView extends StatelessWidget {
  final _Row row;

  const _RowView({required this.row});

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: row.value!.trim()));
    AppSnackBar.show(context, AppStrings.copied(row.label));
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.bodyStrong.copyWith(
      color: row.isAlert ? AppColors.overdueText : AppColors.dark,
    );
    return Padding(
      // A row with a copy button is as tall as the button; the others get
      // the same height from their padding.
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        row.copyable ? 0 : AppSpacing.s14,
        row.copyable ? AppSpacing.s4 : AppSpacing.s16,
        row.copyable ? 0 : AppSpacing.s14,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.iconLg),
        child: Row(
          children: [
            Expanded(flex: 2, child: Text(row.label, style: AppTextStyles.bodyMuted)),
            AppGap.w12,
            Expanded(
              flex: 3,
              child: Text(row.value!.trim(), textAlign: TextAlign.right, style: valueStyle),
            ),
            if (row.copyable)
              IconButton(
                onPressed: () => _copy(context),
                tooltip: AppStrings.copyValue(row.label),
                icon: const Icon(
                  Icons.copy_rounded,
                  size: AppSizes.iconMd,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Amber "Remarks" card with a warning icon, like the web box.
class _RemarksCard extends StatelessWidget {
  final String text;

  const _RemarksCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: AppSizes.accentBar, color: AppColors.amber),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: AppSizes.iconMd,
                          color: AppColors.amber,
                        ),
                        AppGap.w8,
                        Expanded(child: Text(AppStrings.remarks, style: AppTextStyles.bodyStrong)),
                      ],
                    ),
                    AppGap.h8,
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
