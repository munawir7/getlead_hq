import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';

/// Staff Section while loading. Each view has a skeleton in its own shape,
/// so the page does not jump when the data arrives.
enum StaffSkeletonLayout { dashboard, attendance, leave, profile }

class StaffSkeleton extends StatelessWidget {
  final StaffSkeletonLayout layout;

  const StaffSkeleton(this.layout, {super.key});

  @override
  Widget build(BuildContext context) {
    final children = switch (layout) {
      // Four number cards, then a chart.
      StaffSkeletonLayout.dashboard => [const _StatGrid(), AppGap.h16, const _ChartCard()],
      // Today's check-in card, the month numbers, then the history list.
      StaffSkeletonLayout.attendance => [
        const _TodayCard(),
        AppGap.h16,
        const _StatGrid(),
        AppGap.h16,
        const _ListCard(rows: 3),
      ],
      // Apply button, the balance cards, then my requests.
      StaffSkeletonLayout.leave => [
        const AppSkeletonBox(height: AppSizes.buttonHeight, radius: AppSizes.rowRadius),
        AppGap.h16,
        const _StatGrid(),
        AppGap.h16,
        const _ListCard(rows: 3),
      ],
      // Photo and name, then the information sections.
      StaffSkeletonLayout.profile => [
        const _ProfileHeader(),
        AppGap.h16,
        const _ListCard(rows: 2),
        AppGap.h16,
        const _ListCard(rows: 3),
      ],
    };

    return AppShimmer(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid();

  @override
  Widget build(BuildContext context) {
    return AppTwoColumnGrid(
      children: [
        for (var i = 0; i < 4; i++)
          const AppSkeletonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeletonBox(
                  width: AppSizes.iconChip,
                  height: AppSizes.iconChip,
                  radius: AppSizes.radiusMd,
                ),
                AppGap.h12,
                AppSkeletonBox(width: AppSizes.skeletonShort, height: AppSizes.skeletonNumber),
                AppGap.h8,
                AppSkeletonBox(width: AppSizes.skeletonMedium, height: AppSizes.skeletonTextSm),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard();

  static const List<double> _bars = [0.4, 0.7, 0.55, 0.9, 0.35, 0.65, 0.8];

  @override
  Widget build(BuildContext context) {
    return AppSkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSkeletonBox(width: AppSizes.skeletonLong, height: AppSizes.skeletonText),
          AppGap.h16,
          SizedBox(
            height: AppSizes.skeletonChart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bar in _bars) ...[
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: bar,
                      child: const AppSkeletonBox(radius: AppSizes.skeletonBarRadius),
                    ),
                  ),
                  if (bar != _bars.last) AppGap.w10,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    return const AppSkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeletonBox(width: AppSizes.skeletonLong, height: AppSizes.skeletonText),
          AppGap.h8,
          AppSkeletonBox(width: AppSizes.skeletonWide, height: AppSizes.skeletonTextSm),
          AppGap.h16,
          AppSkeletonBox(height: AppSizes.compactButtonHeight, radius: AppSizes.rowRadius),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final int rows;

  const _ListCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSkeletonBox(width: AppSizes.skeletonLong, height: AppSizes.skeletonText),
          for (var i = 0; i < rows; i++) ...[AppGap.h16, const AppSkeletonListTile()],
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return const AppSkeletonCard(
      child: Column(
        children: [
          AppSkeletonCircle(size: AppSizes.avatarLarge),
          AppGap.h12,
          AppSkeletonBox(width: AppSizes.skeletonLong, height: AppSizes.skeletonTextLg),
          AppGap.h8,
          AppSkeletonBox(width: AppSizes.skeletonMedium, height: AppSizes.skeletonTextSm),
        ],
      ),
    );
  }
}
