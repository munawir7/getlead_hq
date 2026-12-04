import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';

class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({
    super.key,
    required this.label,
    required this.count,
    required this.caption,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    this.isLoading = false,
  });
  final String label;
  final int count;
  final String caption;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  /// While loading, the whole card is a shimmering placeholder of the same
  /// size and shape.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final countStyle = AppTextStyles.cardCount.copyWith(color: textColor);
    final radius = BorderRadius.circular(AppSizes.radius);

    final card = Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: radius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTextStyles.cardLabel.copyWith(color: textColor)),
          AppGap.h6,
          Text('$count', style: countStyle),
          AppGap.h4,
          Text(caption, style: AppTextStyles.cardCaption.copyWith(color: textColor)),
        ],
      ),
    );

    if (!isLoading) return card;

    // Loading: the whole card is one shimmering rounded block. The hidden
    // card underneath keeps the exact size, so nothing jumps when the
    // numbers arrive.
    return Stack(
      children: [
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: card,
        ),
        const Positioned.fill(
          child: AppShimmer(
            child: AppSkeletonBox(height: double.infinity, radius: AppSizes.radius),
          ),
        ),
      ],
    );
  }
}
