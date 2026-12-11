import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/presentation/providers/daily_report_provider.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/recent_report_card.dart';
import 'package:provider/provider.dart';

/// "Recent Reports" list with loading, error and empty states.
class RecentReportsSection extends StatelessWidget {
  final ValueChanged<DailyReportEntity> onView;

  const RecentReportsSection({super.key, required this.onView});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyReportProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text('📋', style: AppTextStyles.emojiSmall),
            AppGap.w8,
            Flexible(child: Text(AppStrings.recentReports, style: AppTextStyles.sectionTitle)),
          ],
        ),
        AppGap.h16,
        _buildBody(context, provider),
      ],
    );
  }

  Widget _buildBody(BuildContext context, DailyReportProvider provider) {
    if (provider.isLoadingRecent) {
      return const AppListSkeleton(cards: 3);
    }

    final error = provider.recentError;
    if (error != null) {
      return Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: AppSizes.iconLg),
          AppGap.w8,
          Expanded(child: Text(error, style: AppTextStyles.bodyMuted)),
          TextButton(
            onPressed: () => context.read<DailyReportProvider>().loadRecent(),
            child: const Text(AppStrings.retry, style: AppTextStyles.linkAction),
          ),
        ],
      );
    }

    final reports = provider.recentReports;
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Text(AppStrings.noRecentReports, style: AppTextStyles.bodyMuted),
      );
    }

    return Column(
      children: [
        for (final report in reports)
          RecentReportCard(
            key: ValueKey(report.date),
            date: report.reportDate,
            time: report.time,
            onView: () => onView(report),
          ),
      ],
    );
  }
}
