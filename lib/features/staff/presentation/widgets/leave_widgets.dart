import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';

/// "Annual Leave  0 / 12  [progress]  12 days remaining"
class LeaveBalanceCard extends StatelessWidget {
  final String label;
  final int used;
  final int total;

  const LeaveBalanceCard({super.key, required this.label, required this.used, required this.total});

  @override
  Widget build(BuildContext context) {
    final remaining = (total - used).clamp(0, total);
    final ratio = total == 0 ? 0.0 : (used / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding + AppSpacing.s2),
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
///
/// A pending request has a "Cancel" action (the web "Action" column) when
/// [onCancel] is set; approved and rejected ones have none.
class LeaveRequestCard extends StatelessWidget {
  final LeaveRequestEntity request;

  /// Row number, like the web table's "S.No" column.
  final int? serial;

  final VoidCallback? onCancel;

  /// This request is being cancelled: the action shows a spinner.
  final bool isCancelling;

  const LeaveRequestCard({
    super.key,
    required this.request,
    this.serial,
    this.onCancel,
    this.isCancelling = false,
  });

  bool get _canCancel => request.status == LeaveStatus.pending && onCancel != null;

  @override
  Widget build(BuildContext context) {
    final sameDay = request.days == 1;
    final dates = sameDay
        ? formatDisplayDate(request.fromDate)
        : '${formatShortDate(request.fromDate)} – ${formatDisplayDate(request.toDate)}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s10),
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
                Text(
                  '$serial.',
                  style: AppTextStyles.taskTitle.copyWith(color: AppColors.textMuted),
                ),
                AppGap.w6,
              ],
              Expanded(child: Text(request.leaveLabel, style: AppTextStyles.taskTitle)),
              LeaveStatusBadge(status: request.status),
            ],
          ),
          AppGap.h6,
          Text('$dates  ·  ${AppStrings.dayCount(request.days)}', style: AppTextStyles.taskMeta),
          if (request.reason.isNotEmpty) ...[
            AppGap.h8,
            Text(request.reason, style: AppTextStyles.body),
          ],
          if (_canCancel) ...[
            AppGap.h4,
            Align(
              alignment: Alignment.centerRight,
              child: isCancelling
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.s8),
                      child: AppLoader(size: AppSizes.iconMd),
                    )
                  : TextButton.icon(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(foregroundColor: AppColors.error),
                      icon: const Icon(Icons.close_rounded, size: AppSizes.iconMd),
                      label: const Text(AppStrings.cancel, style: AppTextStyles.semiBold),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Cancel Leave Request" popup, like the web:
///
///   Cancel Leave Request                         ✕
///   Are you sure you want to cancel this **Casual Leave** request?
///   This cannot be undone.
///                                [ Keep ] [ Cancel Request ]
///
/// Returns true when the user confirms.
Future<bool> showCancelLeaveDialog(BuildContext context, LeaveRequestEntity request) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _CancelLeaveDialog(leaveType: request.leaveLabel),
  );
  return confirmed ?? false;
}

class _CancelLeaveDialog extends StatelessWidget {
  final String leaveType;

  const _CancelLeaveDialog({required this.leaveType});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.rowRadius);

    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s12,
              AppSpacing.s8,
              AppSpacing.s12,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(AppStrings.cancelLeaveTitle, style: AppTextStyles.sectionTitle),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const Divider(height: AppSizes.divider, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.body.copyWith(height: 1.5),
                children: [
                  const TextSpan(text: AppStrings.cancelLeaveConfirmStart),
                  TextSpan(text: leaveType, style: AppTextStyles.bold),
                  const TextSpan(text: AppStrings.cancelLeaveConfirmEnd),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              border: const Border(top: BorderSide(color: AppColors.border)),
              borderRadius: BorderRadius.vertical(bottom: radius.bottomLeft),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dark,
                      backgroundColor: AppColors.white,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s18,
                        vertical: AppSpacing.s14,
                      ),
                    ),
                    child: const Text(AppStrings.keep, style: AppTextStyles.semiBold),
                  ),
                ),
                AppGap.w8,
                Flexible(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s18,
                        vertical: AppSpacing.s14,
                      ),
                    ),
                    child: const Text(
                      AppStrings.cancelRequest,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bold,
                    ),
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
