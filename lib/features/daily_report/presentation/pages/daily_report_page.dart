import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/daily_report_entity.dart';
import 'package:getlead_hq/features/daily_report/domain/report_dates.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_form_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/pages/daily_report_view_page.dart';
import 'package:getlead_hq/features/daily_report/presentation/providers/daily_report_provider.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/recent_reports_section.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/report_date_field.dart';
import 'package:getlead_hq/features/home/presentation/home_tab_reselect.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:provider/provider.dart';

class DailyReportPage extends StatefulWidget {
  const DailyReportPage({super.key});

  @override
  State<DailyReportPage> createState() => _DailyReportPageState();
}

class _DailyReportPageState extends State<DailyReportPage> with HomeTabReselect {
  @override
  int get homeTab => HomeProvider.dailyReportTab;

  DateTime _selectedDate = ReportDates.initial(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyReportProvider>().loadRecent();
    });
  }

  /// Recent reports show their own error (with Retry) in their section.
  @override
  Future<String?> refreshTab() async {
    await context.read<DailyReportProvider>().loadRecent();
    return null;
  }

  /// The page can stay open past midnight: a day that has left the 7-day
  /// window goes back to today (the picker also needs a day inside it).
  void _keepDateInWindow(DateTime now) {
    if (!ReportDates.isAllowed(_selectedDate, now)) {
      setState(() => _selectedDate = ReportDates.initial(now));
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    _keepDateInWindow(now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: ReportDates.earliest(now),
      lastDate: ReportDates.latest(now),
      helpText: AppStrings.reportDateWindowHint,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  /// Reports can't be edited on mobile: if the selected date already has a
  /// report it opens read-only, otherwise the form opens for a new report.
  Future<void> _continue() async {
    final now = DateTime.now();
    if (!ReportDates.isAllowed(_selectedDate, now)) {
      _keepDateInWindow(now);
      _showMessage(AppStrings.reportDateOutOfWindow, isError: true);
      return;
    }
    final provider = context.read<DailyReportProvider>();
    final lookup = await provider.findMyReport(toApiDate(_selectedDate));
    if (!mounted) return;

    if (!lookup.ok) {
      _showMessage(provider.actionError ?? AppStrings.unknowError, isError: true);
      return;
    }
    final existing = lookup.report;
    if (existing != null) {
      _openView(existing);
    } else {
      _openForm(_selectedDate);
    }
  }

  /// The staff role picks the report questions (see ReportForms).
  String get _role => context.read<HomeProvider>().staffRole;

  void _openView(DailyReportEntity report) {
    final role = _role;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DailyReportViewPage(report: report, role: role),
      ),
    );
  }

  Future<void> _openForm(DateTime date) async {
    final role = _role;
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DailyReportFormPage(date: date, role: role),
      ),
    );
    if (submitted == true && mounted) _showMessage(AppStrings.reportSubmitted);
  }

  void _showMessage(String message, {bool isError = false}) =>
      AppSnackBar.show(context, message, isError: isError);

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final isOpening = context.select<DailyReportProvider, bool>((p) => p.isOpening);
    final role = formatRole(home.staffRole);
    final subtitle = role.isEmpty ? home.staffName : '${home.staffName} · $role';

    return RefreshIndicator(
      key: refreshKey,
      color: AppColors.primary,
      onRefresh: handleRefresh,
      child: ListView(
        controller: scrollController,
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
                  style: TextStyle(fontSize: AppSizes.emojiMedium),
                ),
                AppGap.h12,
                const Text(
                  AppStrings.dailyReport,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.pageTitle,
                ),
                AppGap.h6,
                Text(subtitle, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted),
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
                RecentReportsSection(onView: _openView),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
