import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';

import '../../domain/entities/daily_report_entity.dart';
import '../providers/daily_report_provider.dart';
import '../widgets/recent_reports_section.dart';
import '../widgets/report_date_field.dart';
import 'daily_report_form_page.dart';

class DailyReportPage extends StatefulWidget {
  const DailyReportPage({super.key});

  @override
  State<DailyReportPage> createState() => _DailyReportPageState();
}

class _DailyReportPageState extends State<DailyReportPage> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyReportProvider>().loadRecent();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  /// Opens the form for the selected date, prefilled if a report exists.
  Future<void> _continue() async {
    final provider = context.read<DailyReportProvider>();
    final lookup = await provider.findMyReport(toApiDate(_selectedDate));
    if (!mounted) return;

    if (!lookup.ok) {
      _showMessage(provider.actionError ?? AppStrings.unknowError, isError: true);
      return;
    }
    _openForm(_selectedDate, lookup.report);
  }

  Future<void> _openForm(DateTime date, DailyReportEntity? existing) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DailyReportFormPage(date: date, existing: existing),
      ),
    );
    if (submitted == true && mounted) {
      _showMessage(
        existing == null ? AppStrings.reportSubmitted : AppStrings.reportUpdated,
      );
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.overdueBg : AppColors.completedBg,
          content: Text(
            message,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isError ? AppColors.overdueText : AppColors.completedText,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final isOpening = context.select<DailyReportProvider, bool>((p) => p.isOpening);
    final role = formatRole(home.staffRole);
    final subtitle = role.isEmpty ? home.staffName : '${home.staffName} · $role';

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<DailyReportProvider>().loadRecent(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '📝',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: AppSizes.emojiLarge),
                ),
                AppGap.h12,
                const Text(
                  AppStrings.dailyReport,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.pageTitle,
                ),
                AppGap.h6,
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMuted,
                ),
                AppGap.h24,
                const Text(AppStrings.reportDate, style: AppTextStyles.fieldLabel),
                AppGap.h8,
                ReportDateField(date: _selectedDate, onTap: _pickDate),
                AppGap.h16,
                AppButton(
                  label: AppStrings.continueLabel,
                  trailingIcon: Icons.arrow_forward,
                  backgroundColor: AppColors.primary,
                  isLoading: isOpening,
                  onPressed: _continue,
                ),
                AppGap.h24,
                const Divider(color: AppColors.border, height: 1),
                AppGap.h24,
                RecentReportsSection(
                  onEdit: (report) => _openForm(report.reportDate, report),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
