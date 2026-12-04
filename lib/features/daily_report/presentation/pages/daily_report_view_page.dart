import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';

import '../../domain/entities/daily_report_entity.dart';
import '../../domain/entities/report_step.dart';
import '../../domain/report_forms.dart';
import '../widgets/report_step_answer.dart';

/// Read-only view of a submitted daily report. Reports cannot be edited
/// from the mobile app.
///
/// Each question of the report's form is shown with its answer; answers
/// saved under keys the form does not know are shown after them, so
/// nothing in the report is hidden.
class DailyReportViewPage extends StatelessWidget {
  final DailyReportEntity report;

  /// The logged-in staff role, used to pick the questions (report rows
  /// from `/reports/my` carry no role).
  final String role;

  const DailyReportViewPage({super.key, required this.report, this.role = ''});

  @override
  Widget build(BuildContext context) {
    final time = formatReportTime(report.time);
    final data = report.data;
    final steps = ReportForms.forReport(data, role: report.role.isNotEmpty ? report.role : role);
    final known = steps.expand((s) => s.dataKeys).toSet();
    final extra = data.keys.where((key) => !known.contains(key) && _text(data[key]).isNotEmpty);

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
            for (final step in steps) ...[
              AppGap.h12,
              _ReportSection(emoji: step.emoji, title: step.question, text: answerText(step, data)),
            ],
            for (final key in extra) ...[
              AppGap.h12,
              _ReportSection(emoji: '📝', title: _keyTitle(key), text: _text(data[key])),
            ],
          ],
        ),
      ),
    );
  }

  /// The answer to [step] as text ('' when not answered):
  /// - a pair: "Scheduled: 3" and "Completed: 2" on separate lines;
  /// - a list: one line per row, "Customer · ₹ 1500 · Renewal".
  static String answerText(ReportStep step, Map<String, dynamic> data) {
    switch (step.kind) {
      case ReportStepKind.single:
        return _text(data[step.key]);
      case ReportStepKind.pair:
        return [
          for (final input in step.inputs)
            if (_text(data[input.key]) case final value when value.isNotEmpty) '${input.label}: $value',
        ].join('\n');
      case ReportStepKind.list:
        final rows = data[step.key];
        if (rows is! List) return _text(rows);
        return [
          for (final row in rows.whereType<Map>())
            [
              for (final column in step.inputs)
                if (_text(row[column.key]) case final value when value.isNotEmpty)
                  switch (column.kind) {
                    ReportInputKind.choice => formatChoice(value),
                    ReportInputKind.decimal when column.label.contains('₹') => '₹ $value',
                    _ => value,
                  },
            ].join('  ·  '),
        ].where((line) => line.isNotEmpty).join('\n');
    }
  }

  /// A saved value as text: 7.0 → "7", lists one per line.
  static String _text(Object? value) => switch (value) {
        null => '',
        double v when v == v.roundToDouble() => v.toInt().toString(),
        List v => v.map(_text).where((t) => t.isNotEmpty).join('\n'),
        Map v => v.values.map(_text).where((t) => t.isNotEmpty).join('  ·  '),
        _ => value.toString().trim(),
      };

  /// "hot_leads" → "Hot leads".
  static String _keyTitle(String key) {
    final words = key.replaceAll('_', ' ').trim();
    return words.isEmpty ? key : words[0].toUpperCase() + words.substring(1);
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
