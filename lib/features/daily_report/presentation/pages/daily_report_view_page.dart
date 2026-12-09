import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';

import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/report_answers.dart';

/// Read-only view of a submitted daily report. Reports cannot be edited
/// from the mobile app.
///
/// The questions and answers come from [ReportAnswers] (domain); this
/// page only shows them.
class DailyReportViewPage extends StatelessWidget {
  final DailyReportEntity report;

  /// The logged-in staff role, used to pick the questions (report rows
  /// from `/reports/my` carry no role).
  final String role;

  const DailyReportViewPage({super.key, required this.report, this.role = ''});

  @override
  Widget build(BuildContext context) {
    final time = formatReportTime(report.time);
    final answers = ReportAnswers.of(
      report.data,
      role: report.role.isNotEmpty ? report.role : role,
    );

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
            for (final answer in answers) ...[
              AppGap.h12,
              _ReportSection(emoji: answer.emoji, title: answer.title, text: answer.text),
            ],
          ],
        ),
      ),
    );
  }
}

/// One answer of the report; answers left empty show "Not added".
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
