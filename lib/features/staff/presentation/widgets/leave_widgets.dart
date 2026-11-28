import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../domain/entities/leave_request_entity.dart';

/// "Annual Leave  0 / 12  [progress]  12 days remaining"
class LeaveBalanceCard extends StatelessWidget {
  final String label;
  final int used;
  final int total;

  const LeaveBalanceCard({
    super.key,
    required this.label,
    required this.used,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (total - used).clamp(0, total);
    final ratio = total == 0 ? 0.0 : (used / total).clamp(0.0, 1.0);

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
          Text(label, style: AppTextStyles.body),
          AppGap.h8,
          Text.rich(
            TextSpan(
              text: '$used',
              style: AppTextStyles.statValue,
              children: [TextSpan(text: ' / $total', style: AppTextStyles.statTotal)],
            ),
          ),
          AppGap.h12,
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.progressHeight),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: AppSizes.progressHeight,
              color: AppColors.primary,
              backgroundColor: AppColors.border,
            ),
          ),
          AppGap.h12,
          Text(AppStrings.daysRemaining(remaining), style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}

class LeaveStatusBadge extends StatelessWidget {
  final LeaveStatus status;

  const LeaveStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      LeaveStatus.pending => const AppBadge(
          label: AppStrings.pending,
          background: AppColors.dueTodayBg,
          border: AppColors.dueTodayBorder,
          textColor: AppColors.dueTodayText,
        ),
      LeaveStatus.approved => const AppBadge(
          label: AppStrings.approved,
          background: AppColors.completedBg,
          border: AppColors.completedBorder,
          textColor: AppColors.completedText,
        ),
      LeaveStatus.rejected => const AppBadge(
          label: AppStrings.rejected,
          background: AppColors.overdueBg,
          border: AppColors.overdueBorder,
          textColor: AppColors.overdueText,
        ),
    };
  }
}

/// Mobile card version of one row in the web "Leave Requests" table.
class LeaveRequestCard extends StatelessWidget {
  final LeaveRequestEntity request;

  /// Row number, like the web table's "S.No" column.
  final int? serial;

  const LeaveRequestCard({super.key, required this.request, this.serial});

  @override
  Widget build(BuildContext context) {
    final sameDay = request.days == 1;
    final dates = sameDay
        ? formatDisplayDate(request.fromDate)
        : '${formatShortDate(request.fromDate)} – ${formatDisplayDate(request.toDate)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (serial != null) ...[
                Text('$serial.', style: AppTextStyles.taskTitle.copyWith(color: AppColors.textMuted)),
                const SizedBox(width: 6),
              ],
              Expanded(child: Text(request.leaveLabel, style: AppTextStyles.taskTitle)),
              LeaveStatusBadge(status: request.status),
            ],
          ),
          AppGap.h6,
          Text(
            '$dates  ·  ${AppStrings.dayCount(request.days)}',
            style: AppTextStyles.taskMeta,
          ),
          if (request.reason.isNotEmpty) ...[
            AppGap.h8,
            Text(request.reason, style: AppTextStyles.body),
          ],
        ],
      ),
    );
  }
}
