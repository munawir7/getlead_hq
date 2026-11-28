import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/asset_entity.dart';

extension AssetStatusX on AssetStatus {
  String get label => switch (this) {
        AssetStatus.active => AppStrings.assetActive,
        AssetStatus.inRepair => AppStrings.assetInRepair,
        AssetStatus.maintenance => AppStrings.assetMaintenance,
        AssetStatus.retired => AppStrings.assetRetired,
      };

  /// Shades of red, like the web donut.
  Color get chartColor => switch (this) {
        AssetStatus.active => AppColors.primary,
        AssetStatus.inRepair => AppColors.absent,
        AssetStatus.maintenance => AppColors.redLight,
        AssetStatus.retired => AppColors.textMuted,
      };
}

class AssetStatusBadge extends StatelessWidget {
  final AssetStatus status;

  const AssetStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      AssetStatus.active => const AppBadge(
          label: AppStrings.assetActive,
          background: AppColors.completedBg,
          border: AppColors.completedBorder,
          textColor: AppColors.completedText,
        ),
      AssetStatus.inRepair => const AppBadge(
          label: AppStrings.assetInRepair,
          background: AppColors.dueTodayBg,
          border: AppColors.dueTodayBorder,
          textColor: AppColors.dueTodayText,
        ),
      AssetStatus.maintenance => const AppBadge(
          label: AppStrings.assetMaintenance,
          background: AppColors.orangeBg,
          border: AppColors.orangeBg,
          textColor: AppColors.orangeText,
        ),
      AssetStatus.retired => const AppBadge(
          label: AppStrings.assetRetired,
          background: AppColors.fieldFill,
          border: AppColors.border,
          textColor: AppColors.textMuted,
        ),
    };
  }
}

/// Soft red pill for the asset type ("printer", "mobile").
class AssetTypePill extends StatelessWidget {
  final String type;

  const AssetTypePill({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: type,
      background: AppColors.overdueBg,
      border: AppColors.overdueBg,
      textColor: AppColors.primary,
    );
  }
}

/// "TOTAL ASSETS  144  • 137 active"
class AssetStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color dotColor;
  final String caption;

  const AssetStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.dotColor,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding + 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.tileLabel),
          AppGap.h8,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.statValue.copyWith(color: valueColor)),
          ),
          AppGap.h6,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Container(
                  width: AppSizes.legendDot - 2,
                  height: AppSizes.legendDot - 2,
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(caption, style: AppTextStyles.bodyMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Card with a title and a grey count chip on the right ("Top 8").
class AssetChartCard extends StatelessWidget {
  final String title;
  final String chip;
  final Widget child;

  const AssetChartCard({super.key, required this.title, required this.chip, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                ),
                child: Text(chip, style: AppTextStyles.badge.copyWith(color: AppColors.textMuted)),
              ),
            ],
          ),
          AppGap.h16,
          child,
        ],
      ),
    );
  }
}

/// Horizontal bars, darkest red for the biggest type. Built with plain
/// widgets so long type names wrap cleanly and counts are always readable.
///
/// Tapping a row shows a dark tooltip with the type and its count
/// ("other · 47 assets") and highlights that bar, like hovering on the web.
class AssetsByTypeChart extends StatefulWidget {
  final List<MapEntry<String, int>> data;

  const AssetsByTypeChart({super.key, required this.data});

  @override
  State<AssetsByTypeChart> createState() => _AssetsByTypeChartState();
}

class _AssetsByTypeChartState extends State<AssetsByTypeChart> {
  static const double _labelWidth = 92;
  static const double _barHeight = 22;
  static const Duration _tooltipDuration = Duration(seconds: 2);

  /// Bar highlighted while its tooltip is visible.
  int? _selected;
  Timer? _clearTimer;

  @override
  void dispose() {
    _clearTimer?.cancel();
    super.dispose();
  }

  void _select(int index) {
    _clearTimer?.cancel();
    setState(() => _selected = index);
    _clearTimer = Timer(_tooltipDuration, () {
      if (mounted) setState(() => _selected = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final maxValue = data.fold<int>(0, (m, e) => math.max(m, e.value));

    return Column(
      children: [
        for (var i = 0; i < data.length; i++)
          Tooltip(
            triggerMode: TooltipTriggerMode.tap,
            showDuration: _tooltipDuration,
            preferBelow: false,
            verticalOffset: _barHeight / 2 + 4,
            onTriggered: () => _select(i),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.dark,
              borderRadius: BorderRadius.circular(AppSizes.rowRadius - 4),
            ),
            richMessage: TextSpan(
              children: [
                TextSpan(
                  text: data[i].key,
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.white),
                ),
                TextSpan(
                  text: '\n${AppStrings.assetCount(data[i].value)}',
                  style: AppTextStyles.body.copyWith(color: AppColors.white, height: 1.6),
                ),
              ],
            ),
            child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(
                    data[i].key,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMuted.copyWith(color: AppColors.dark),
                  ),
                ),
                AppGap.w8,
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: maxValue == 0 ? 0 : math.max(0.03, data[i].value / maxValue),
                      child: Container(
                        height: _barHeight,
                        decoration: BoxDecoration(
                          // Fades from full red to light red down the list;
                          // the tapped bar turns strong red.
                          color: _selected == i
                              ? AppColors.primaryDark
                              : AppColors.primary.withValues(
                                  alpha: 1 - (i / math.max(1, data.length)) * 0.85,
                                ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
                AppGap.w8,
                SizedBox(
                  width: 28,
                  child: Text('${data[i].value}', style: AppTextStyles.bodyStrong),
                ),
              ],
            ),
            ),
          ),
      ],
    );
  }
}

/// Donut with a legend ("Active · 137").
///
/// Tapping a slice (or its legend row, easier for thin slices) shows a dark
/// tooltip like the web: "Active" / "Active: 137 (95.1%)", and that slice
/// grows a little so it stands out.
class StatusBreakdownChart extends StatefulWidget {
  final Map<AssetStatus, int> data;

  const StatusBreakdownChart({super.key, required this.data});

  @override
  State<StatusBreakdownChart> createState() => _StatusBreakdownChartState();
}

class _StatusBreakdownChartState extends State<StatusBreakdownChart> {
  static const double _size = 150;
  static const double _tooltipHalfWidth = 90;
  static const Duration _tooltipDuration = Duration(milliseconds: 2500);

  int? _selected;
  Offset _tooltipAt = Offset.zero;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _show(int index, Offset at) {
    _hideTimer?.cancel();
    setState(() {
      _selected = index;
      _tooltipAt = at;
    });
    _hideTimer = Timer(_tooltipDuration, _hide);
  }

  void _hide() {
    _hideTimer?.cancel();
    if (mounted && _selected != null) setState(() => _selected = null);
  }

  void _onChartTouch(FlTouchEvent event, PieTouchResponse? response) {
    if (event is! FlTapUpEvent) return;
    final index = response?.touchedSection?.touchedSectionIndex ?? -1;
    if (index < 0) {
      _hide(); // tapped the empty middle or outside the ring
    } else {
      _show(index, event.localPosition);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.data.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    final selected = _selected;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                SizedBox(
                  width: _size,
                  height: _size,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: _size * 0.3,
                      sectionsSpace: 3,
                      startDegreeOffset: -90,
                      pieTouchData: PieTouchData(touchCallback: _onChartTouch),
                      sections: [
                        for (var i = 0; i < entries.length; i++)
                          PieChartSectionData(
                            value: entries[i].value.toDouble(),
                            color: entries[i].key.chartColor,
                            radius: _size * (i == selected ? 0.2 : 0.16),
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                ),
                AppGap.w16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < entries.length; i++)
                        InkWell(
                          borderRadius: BorderRadius.circular(AppSizes.rowRadius - 4),
                          // Tooltip above the ring for legend taps.
                          onTap: () => _show(i, const Offset(_size / 2, _size * 0.12)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: AppSizes.legendDot + 4,
                                  height: AppSizes.legendDot + 4,
                                  decoration: BoxDecoration(
                                    color: entries[i].key.chartColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                AppGap.w8,
                                Expanded(
                                  child: Text(
                                    '${entries[i].key.label} · ${entries[i].value}',
                                    style: AppTextStyles.rowTitle.copyWith(
                                      fontWeight: i == selected ? FontWeight.w700 : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (selected != null && selected < entries.length)
              Positioned(
                // Centred on the tap, but kept inside the card.
                left: _tooltipAt.dx.clamp(
                  _tooltipHalfWidth,
                  math.max(_tooltipHalfWidth, constraints.maxWidth - _tooltipHalfWidth),
                ),
                top: _tooltipAt.dy,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, -1.15),
                  child: IgnorePointer(
                    child: _ChartTooltip(
                      title: entries[selected].key.label,
                      line: AppStrings.statusShare(
                        entries[selected].key.label,
                        entries[selected].value,
                        total == 0 ? 0 : entries[selected].value * 100 / total,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Dark rounded box with a bold title and one line, like the web charts.
class _ChartTooltip extends StatelessWidget {
  final String title;
  final String line;

  const _ChartTooltip({required this.title, required this.line});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius - 4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.white)),
          AppGap.h4,
          Text(line, style: AppTextStyles.body.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }
}

/// Mobile card version of one row in the web asset table.
class AssetCard extends StatelessWidget {
  final AssetEntity asset;
  final VoidCallback onTap;

  const AssetCard({super.key, required this.asset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final purchase = asset.purchaseDate;
    final remarks = asset.remarks;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.cardPadding + 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.rowRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tag and type wrap onto two lines when space is short.
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            asset.tag,
                            style: AppTextStyles.tileLabel.copyWith(color: AppColors.dark, fontSize: 12),
                          ),
                          AssetTypePill(type: asset.type),
                        ],
                      ),
                    ),
                    AppGap.w8,
                    AssetStatusBadge(status: asset.status),
                  ],
                ),
                AppGap.h8,
                Text(
                  asset.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.taskTitle,
                ),
                AppGap.h8,
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _Meta(icon: Icons.person_outline, text: asset.ownerName ?? AppStrings.unassigned),
                    if (purchase != null)
                      _Meta(icon: Icons.calendar_today_outlined, text: formatMediumDate(purchase)),
                  ],
                ),
                if (remarks != null && remarks.isNotEmpty) ...[
                  AppGap.h6,
                  Text(remarks, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.taskMeta),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.taskMeta),
        ),
      ],
    );
  }
}
