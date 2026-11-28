import 'package:flutter/material.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';

import '../../domain/entities/daily_report_entity.dart';
import '../providers/daily_report_provider.dart';

class _ReportStep {
  final String emoji;
  final String question;

  const _ReportStep(this.emoji, this.question);
}

/// 3-step report form: key tasks (required), decisions (skippable), notes.
/// Opens prefilled when [existing] is given (edit mode).
class DailyReportFormPage extends StatefulWidget {
  final DateTime date;
  final DailyReportEntity? existing;

  const DailyReportFormPage({super.key, required this.date, this.existing});

  @override
  State<DailyReportFormPage> createState() => _DailyReportFormPageState();
}

class _DailyReportFormPageState extends State<DailyReportFormPage> {
  static const _steps = [
    _ReportStep('✅', AppStrings.reportStepTasks),
    _ReportStep('🎯', AppStrings.reportStepDecisions),
    _ReportStep('📝', AppStrings.reportStepNotes),
  ];
  static const int _decisionsStep = 1;

  late final List<TextEditingController> _controllers;
  int _step = 0;
  String? _error;

  bool get _isLast => _step == _steps.length - 1;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _controllers = [
      TextEditingController(text: existing?.tasks ?? ''),
      TextEditingController(text: existing?.decisions ?? ''),
      TextEditingController(text: existing?.notes ?? ''),
    ];
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _next() {
    if (_step == 0 && _controllers[0].text.trim().isEmpty) {
      setState(() => _error = AppStrings.reportTasksRequired);
      return;
    }
    setState(() {
      _error = null;
      _step++;
    });
  }

  void _back() => setState(() {
        _error = null;
        _step--;
      });

  void _skip() {
    _controllers[_step].clear();
    _next();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final provider = context.read<DailyReportProvider>();

    final ok = await provider.submit(
      date: toApiDate(widget.date),
      tasks: _controllers[0].text,
      decisions: _controllers[1].text,
      notes: _controllers[2].text,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    AppSnackBar.show(context, provider.actionError ?? AppStrings.reportSubmitFailed, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<DailyReportProvider, bool>((p) => p.isSubmitting);
    final step = _steps[_step];

    return PopScope(
      // System back goes to the previous step before leaving the form.
      canPop: _step == 0 && !isSubmitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0 && !isSubmitting) _back();
      },
      child: Scaffold(
        appBar: AppAppBar(
          title: widget.existing == null
              ? AppStrings.newReport
              : AppStrings.editReport,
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
                      Text(
                        step.emoji,
                        style: const TextStyle(fontSize: AppSizes.emojiLarge),
                      ),
                      AppGap.h12,
                      Text(
                        step.question,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.question,
                      ),
                      AppGap.h16,
                      _ReportTextArea(
                        key: ValueKey(_step),
                        controller: _controllers[_step],
                        errorText: _error,
                        enabled: !isSubmitting,
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                      ),
                    ],
                  ),
                ),
                AppGap.h24,
                // Buttons share the width (labels shrink with "…" if needed),
                // so Back / Skip / Next always fit on small phones.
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
                    if (_step == _decisionsStep) ...[
                      TextButton(
                        onPressed: _skip,
                        child: const Text(
                          AppStrings.skip,
                          style: AppTextStyles.stepLabel,
                        ),
                      ),
                      AppGap.w8,
                    ],
                    Expanded(
                      child: AppButton(
                        expanded: false,
                        label: _isLast ? AppStrings.submit : AppStrings.next,
                        trailingIcon:
                            _isLast ? Icons.check_box : Icons.arrow_forward,
                        backgroundColor:
                            _isLast ? AppColors.primaryDark : AppColors.primary,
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

class _ReportTextArea extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final bool enabled;
  final ValueChanged<String> onChanged;

  const _ReportTextArea({
    super.key,
    required this.controller,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
  });

  static OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: true,
      minLines: 5,
      maxLines: 10,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      style: AppTextStyles.body,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: AppStrings.typeHere,
        hintStyle: AppTextStyles.bodyMuted,
        errorText: errorText,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 1.5),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.5),
      ),
    );
  }
}
