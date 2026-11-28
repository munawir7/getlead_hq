import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../domain/entities/daily_report_entity.dart';
import '../providers/daily_report_provider.dart';
import 'recent_report_card.dart';

/// "Recent Reports" list with loading, error and empty states.
class RecentReportsSection extends StatelessWidget {
  final ValueChanged<DailyReportEntity> onEdit;

  const RecentReportsSection({super.key, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyReportProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text('📋', style: TextStyle(fontSize: AppSizes.emojiSmall)),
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: AppLoader()),
      );
    }

    final error = provider.recentError;
    if (error != null) {
      return Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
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
        padding: EdgeInsets.symmetric(vertical: 12),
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
            onEdit: () => onEdit(report),
          ),
      ],
    );
  }
}
