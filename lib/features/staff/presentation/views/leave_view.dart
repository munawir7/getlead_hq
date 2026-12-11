import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_compact_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/presentation/providers/leave_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/leave_widgets.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_skeletons.dart';
import 'package:provider/provider.dart';

class LeaveView extends StatelessWidget {
  const LeaveView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeaveProvider>();

    if (provider.isLoading && provider.balances.isEmpty) {
      return const StaffSkeleton(StaffSkeletonLayout.leave);
    }
    final error = provider.error;
    if (error != null && provider.balances.isEmpty) {
      return AppErrorView(message: error, onRetry: provider.load);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(AppStrings.leaveManagement, style: AppTextStyles.question),
        AppGap.h16,
        AppButton(
          label: AppStrings.applyForLeave,
          trailingIcon: Icons.add,
          backgroundColor: AppColors.primary,
          onPressed: provider.balances.isEmpty ? null : () => AppNavigation.openApplyLeave(context),
        ),
        AppGap.h16,
        AppTwoColumnGrid(
          children: [
            for (final balance in provider.balances)
              LeaveBalanceCard(label: balance.label, used: balance.used, total: balance.total),
            LeaveBalanceCard(
              label: AppStrings.totalLeave,
              used: provider.totalUsed,
              total: provider.totalAllowance,
            ),
          ],
        ),
        AppGap.h16,
        const _LeaveRequestsCard(),
      ],
    );
  }
}

class _LeaveRequestsCard extends StatelessWidget {
  const _LeaveRequestsCard();

  static const Map<LeaveStatus?, String> _tabs = {
    null: AppStrings.all,
    LeaveStatus.pending: AppStrings.pending,
    LeaveStatus.approved: AppStrings.approved,
    LeaveStatus.rejected: AppStrings.rejected,
  };

  Future<void> _cancel(BuildContext context, LeaveRequestEntity request) async {
    if (!await showCancelLeaveDialog(context, request) || !context.mounted) return;

    final provider = context.read<LeaveProvider>();
    final ok = await provider.cancelLeave(request);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      ok ? AppStrings.leaveCancelled : (provider.actionError ?? AppStrings.unknowError),
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeaveProvider>();
    final read = context.read<LeaveProvider>();
    final requests = provider.pageRequests;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.leaveRequests, style: AppTextStyles.sectionTitle),
          AppGap.h12,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final entry in _tabs.entries)
                  _StatusTab(
                    label: entry.value,
                    isSelected: provider.statusFilter == entry.key,
                    onTap: () => context.read<LeaveProvider>().setStatusFilter(entry.key),
                  ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: AppSizes.divider),
          AppGap.h16,
          // "Show [10]" entries per page, like the web table.
          Row(
            children: [
              const Text(AppStrings.show, style: AppTextStyles.body),
              AppGap.w8,
              SizedBox(
                width: AppSizes.pageSizeDropdownWidth,
                child: AppCompactDropdown<int>(
                  value: provider.pageSize,
                  options: {for (final n in LeaveProvider.pageSizeOptions) n: '$n'},
                  onChanged: read.setPageSize,
                ),
              ),
            ],
          ),
          AppGap.h12,
          AppSearchField(
            hintText: AppStrings.searchRequests,
            initialValue: read.searchQuery,
            onChanged: read.search,
          ),
          AppGap.h16,
          if (requests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Center(
                child: Text(
                  provider.hasAnyRequests
                      ? AppStrings.noMatchingRequests
                      : AppStrings.noLeaveRequests,
                  style: AppTextStyles.bodyMuted,
                ),
              ),
            )
          else
            for (var i = 0; i < requests.length; i++)
              LeaveRequestCard(
                key: ValueKey(requests[i].id),
                request: requests[i],
                serial: provider.firstEntry + i,
                onCancel: () => _cancel(context, requests[i]),
                isCancelling: provider.cancellingId == requests[i].id,
              ),
          const Divider(color: AppColors.border, height: AppSizes.divider),
          AppGap.h12,
          Text(
            AppStrings.showingEntries(
              provider.firstEntry,
              provider.lastEntry,
              provider.requests.length,
            ),
            style: AppTextStyles.body,
          ),
          AppGap.h4,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: provider.hasPreviousPage ? read.previousPage : null,
                child: const Text(AppStrings.previous),
              ),
              TextButton(
                onPressed: provider.hasNextPage ? read.nextPage : null,
                child: const Text(AppStrings.nextPage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusTab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.dark : Colors.transparent,
              width: AppSizes.borderThick,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.rowTitle.copyWith(
            color: isSelected ? AppColors.dark : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
