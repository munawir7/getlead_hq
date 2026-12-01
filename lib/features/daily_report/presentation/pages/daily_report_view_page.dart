import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';

import '../../domain/entities/daily_report_entity.dart';

/// Read-only view of a submitted daily report. Reports cannot be edited
/// from the mobile app.
class DailyReportViewPage extends StatelessWidget {
  final DailyReportEntity report;

  const DailyReportViewPage({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final time = formatReportTime(report.time);

    return Scaffold(
      appBar: const AppAppBar(title: AppStrings.viewReport),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          children: [
            Text(formatDisplayDate(report.reportDate), style: AppTextStyles.pageTitle),
            if (time.isNotEmpty) ...[
              AppGap.h4,
              Text(AppStrings.submittedAt(time), style: AppTextStyles.bodyMuted),
            ],
            AppGap.h16,
            _ReportSection(emoji: '✅', title: AppStrings.reportStepTasks, text: report.tasks),
            AppGap.h12,
            _ReportSection(emoji: '🎯', title: AppStrings.reportStepDecisions, text: report.decisions),
            AppGap.h12,
            _ReportSection(emoji: '📝', title: AppStrings.reportStepNotes, text: report.notes),
          ],
        ),
      ),
    );
  }
}

/// One answer of the report; optional answers left empty show "Not added".
class _ReportSection extends StatelessWidget {
  final String emoji;
  final String title;
  final String text;

  const _ReportSection({required this.emoji, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final value = text.trim();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: AppSizes.iconSize)),
              AppGap.w8,
              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
            ],
          ),
          AppGap.h12,
          Text(
            value.isEmpty ? AppStrings.notAdded : value,
            style: value.isEmpty
                ? AppTextStyles.bodyMuted
                : AppTextStyles.body.copyWith(color: AppColors.dark, height: 1.5),
          ),
        ],
      ),
    );
  }
}
