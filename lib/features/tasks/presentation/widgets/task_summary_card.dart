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

  /// While loading, the number is a shimmering placeholder. The card keeps
  /// its colours, label and size, so nothing jumps when the data arrives.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final countStyle = AppTextStyles.cardCount.copyWith(color: textColor);

    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTextStyles.cardLabel.copyWith(color: textColor)),
          AppGap.h6,
          if (isLoading)
            // A hidden "0" keeps the exact height of the number.
            Stack(
              alignment: Alignment.centerLeft,
              children: [
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text('0', style: countStyle),
                ),
                const AppShimmer(child: AppSkeletonBox(width: 40, height: 26)),
              ],
            )
          else
            Text('$count', style: countStyle),
          AppGap.h4,
          Text(caption, style: AppTextStyles.cardCaption.copyWith(color: textColor)),
        ],
      ),
    );
  }
}
