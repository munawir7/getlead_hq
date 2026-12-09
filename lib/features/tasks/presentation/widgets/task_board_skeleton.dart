import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';

/// My Tasks while the tasks load: status columns with placeholder task
/// cards (title, priority dot, date and the assignee avatar), the same
/// shape as the real board.
class TaskBoardSkeleton extends StatelessWidget {
  /// Placeholder cards in each column.
  static const List<int> _cardsPerColumn = [2, 2, 1];

  const TaskBoardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          for (final cards in _cardsPerColumn)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
              child: AppSkeletonCard(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.cardPadding,
                  AppSizes.cardPadding,
                  AppSizes.cardPadding,
                  2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        AppSkeletonCircle(size: AppSizes.legendDot),
                        AppGap.w8,
                        AppSkeletonBox(width: 90, height: 14),
                        Spacer(),
                        AppSkeletonBox(width: 16, height: 14),
                      ],
                    ),
                    AppGap.h12,
                    for (var i = 0; i < cards; i++) const _TaskCardSkeleton(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskCardSkeleton extends StatelessWidget {
  const _TaskCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: AppSkeletonCard(
        radius: AppSizes.rowRadius,
        padding: EdgeInsets.all(AppSizes.cardPadding + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FractionallySizedBox(widthFactor: 0.8, child: AppSkeletonBox(height: 14)),
            AppGap.h12,
            Row(
              children: [
                AppSkeletonBox(width: 64, height: 20, radius: 10),
                Spacer(),
                AppSkeletonCircle(size: 30),
              ],
            ),
            AppGap.h8,
            AppSkeletonBox(width: 80, height: 10),
          ],
        ),
      ),
    );
  }
}
