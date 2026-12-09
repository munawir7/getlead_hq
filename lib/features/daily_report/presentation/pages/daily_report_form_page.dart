import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_dialog.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/daily_report/domain/entities/report_step.dart';
import 'package:getlead_hq/features/daily_report/domain/report_forms.dart';
import 'package:getlead_hq/features/daily_report/presentation/providers/daily_report_provider.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/report_step_answer.dart';
import 'package:getlead_hq/features/reminders/presentation/report_reminder_controller.dart';
import 'package:provider/provider.dart';

/// Step-by-step form for a NEW report, one question per step. The
/// questions depend on the staff role, like the web (see ReportForms);
/// every answer is optional. Existing reports are read-only (see
/// DailyReportViewPage).
class DailyReportFormPage extends StatefulWidget {
  final DateTime date;

  /// The logged-in staff role ("sales_rep", "hr"...), which picks the questions.
  final String role;

  const DailyReportFormPage({super.key, required this.date, this.role = ''});

  @override
  State<DailyReportFormPage> createState() => _DailyReportFormPageState();
}

class _DailyReportFormPageState extends State<DailyReportFormPage> {
  late final List<ReportStep> _steps = ReportForms.forRole(widget.role);

  /// Text boxes by input key, created when first shown and kept while
  /// moving between steps.
  final Map<String, TextEditingController> _boxes = {};

  /// Rows of each list question (starting with one empty row).
  late final Map<String, List<ReportListRow>> _rows = {
    for (final step in _steps)
      if (step.kind == ReportStepKind.list) step.key: [ReportListRow(step.inputs)],
  };

  int _step = 0;

  bool get _isLast => _step == _steps.length - 1;

  TextEditingController _box(String key) => _boxes.putIfAbsent(key, TextEditingController.new);

  void _addRow(ReportStep step) => setState(() => _rows[step.key]!.add(ReportListRow(step.inputs)));

  void _removeRow(ReportStep step, int index) =>
      setState(() => _rows[step.key]!.removeAt(index).dispose());

  @override
  void dispose() {
    for (final box in _boxes.values) {
      box.dispose();
    }
    for (final rows in _rows.values) {
      for (final row in rows) {
        row.dispose();
      }
    }
    super.dispose();
  }

  void _next() => setState(() => _step++);

  void _back() => setState(() => _step--);

  /// True once anything has been typed (choices start with a default, so
  /// they don't count).
  bool get _hasAnswers {
    bool typed(TextEditingController box) => box.text.trim().isNotEmpty;
    return _boxes.values.any(typed) ||
        _rows.values.any((rows) => rows.any((row) => row.boxes.values.any(typed)));
  }

  /// Leaves the form; asks first when answers would be lost.
  Future<void> _leave() async {
    if (_hasAnswers) {
      final discard = await AppDialog.show(
        context,
        title: AppStrings.discardReportTitle,
        message: AppStrings.discardReportBody,
        confirmText: AppStrings.discard,
        cancelText: AppStrings.keepEditing,
        isDestructive: true,
      );
      if (discard != true || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final provider = context.read<DailyReportProvider>();
    final reminder = ReportReminderController.maybeOf(context);

    final ok = await provider.submit(
      date: toApiDate(widget.date),
      steps: _steps,
      values: {for (final e in _boxes.entries) e.key: e.value.text},
      rows: {
        for (final e in _rows.entries) e.key: [for (final row in e.value) row.values],
      },
    );
    if (!mounted) return;

    if (ok) {
      // Report done: no reminder needed tonight.
      reminder?.sync();
      Navigator.of(context).pop(true);
      return;
    }
    AppSnackBar.show(context, provider.actionError ?? AppStrings.reportSubmitFailed, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.select<DailyReportProvider, bool>((p) => p.isSubmitting);
    final step = _steps[_step];

    return PopScope(
      // Leaving is handled here: system back goes to the previous step,
      // and on the first step asks before throwing typed answers away.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || isSubmitting) return;
        if (_step > 0) {
          _back();
        } else {
          _leave();
        }
      },
      child: Scaffold(
        appBar: AppAppBar(
          title: AppStrings.newReport,
          // The arrow always goes back to Daily Report, from any step
          // (the Back button below moves between steps).
          onBackPressed: () {
            if (!isSubmitting) _leave();
          },
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${AppStrings.stepOf(_step + 1, _steps.length)}  ·  '
                  '${formatDisplayDate(widget.date)}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.stepLabel,
                ),
                AppGap.h12,
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.progressHeight),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: (_step + 1) / _steps.length),
                    duration: const Duration(milliseconds: 250),
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: AppSizes.progressHeight,
                      color: AppColors.primary,
                      backgroundColor: AppColors.border,
                    ),
                  ),
                ),
                AppGap.h24,
                AppCard(
                  child: Column(
                    children: [
                      Text(step.emoji, style: const TextStyle(fontSize: AppSizes.emojiLarge)),
                      AppGap.h12,
                      Text(
                        step.question,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.question,
                      ),
                      AppGap.h16,
                      ReportStepAnswer(
                        key: ValueKey(_step),
                        step: step,
                        controllerFor: _box,
                        rows: _rows[step.key] ?? const [],
                        enabled: !isSubmitting,
                        onAddRow: () => _addRow(step),
                        onRemoveRow: (i) => _removeRow(step, i),
                        onChoice: (i, key, value) =>
                            setState(() => _rows[step.key]![i].choices[key] = value),
                      ),
                    ],
                  ),
                ),
                AppGap.h24,
                // Buttons share the width (labels shrink with "…" if needed),
                // so Back / Next always fit on small phones.
                Row(
                  children: [
                    if (_step > 0) ...[
                      Expanded(
                        child: AppSecondaryButton(
                          label: AppStrings.back,
                          leadingIcon: Icons.arrow_back,
                          onPressed: isSubmitting ? null : _back,
                        ),
                      ),
                      AppGap.w8,
                    ] else
                      const Spacer(),
                    Expanded(
                      child: AppButton(
                        expanded: false,
                        label: _isLast ? AppStrings.submit : AppStrings.next,
                        trailingIcon: _isLast ? Icons.check_box : Icons.arrow_forward,
                        backgroundColor: _isLast ? AppColors.primaryDark : AppColors.primary,
                        isLoading: isSubmitting,
                        onPressed: _isLast ? _submit : _next,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
