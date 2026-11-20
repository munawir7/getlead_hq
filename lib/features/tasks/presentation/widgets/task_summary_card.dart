import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';


class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({
    super.key,
    required this.label,
    required this.count,
    required this.caption,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });
  final String label;
  final int count;
  final String caption;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(AppSizes.radius)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.cardLabel.copyWith(color: textColor)
          ),
         AppGap.h6,
          Text('$count',
          style: AppTextStyles.cardCount.copyWith(color: textColor),
          ),
          AppGap.h4,
          Text(caption, style: AppTextStyles.cardCaption.copyWith(color: textColor),)
        ],
      ),
    );
  }
}