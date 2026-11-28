import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/leave_request_entity.dart';
import '../providers/leave_provider.dart';

/// Opens Apply for Leave from anywhere (Leave tab, Dashboard quick action).
/// Makes sure leave balances are loaded first, and shows the result.
/// Returns true when a request was submitted.
Future<bool> openApplyLeave(BuildContext context) async {
  final leave = context.read<LeaveProvider>();
  if (leave.balances.isEmpty) {
    await leave.load();
    if (!context.mounted) return false;
    if (leave.balances.isEmpty) {
      AppSnackBar.show(context, leave.error ?? AppStrings.unknowError, isError: true);
      return false;
    }
  }

  final submitted = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const ApplyLeavePage()),
  );
  if (submitted == true && context.mounted) {
    AppSnackBar.show(context, AppStrings.leaveApplied);
    return true;
  }
  return false;
}

class ApplyLeavePage extends StatefulWidget {
  const ApplyLeavePage({super.key});

  @override
  State<ApplyLeavePage> createState() => _ApplyLeavePageState();
}

class _ApplyLeavePageState extends State<ApplyLeavePage> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  late String _leaveType;
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _fromError;
  String? _toError;

  @override
  void initState() {
    super.initState();
    _leaveType = context.read<LeaveProvider>().balances.first.type;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick({DateTime? initial, required DateTime first}) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initial ?? (first.isAfter(now) ? first : now),
      firstDate: first,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
  }

  Future<void> _pickFrom() async {
    final now = DateTime.now();
    final picked = await _pick(
      initial: _fromDate,
      first: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30)),
    );
    if (picked == null) return;
    setState(() {
      _fromDate = picked;
      _fromError = null;
      final to = _toDate;
      if (to != null && to.isBefore(picked)) _toDate = null;
    });
  }

  Future<void> _pickTo() async {
    final from = _fromDate;
    if (from == null) {
      setState(() => _fromError = AppStrings.fromDateRequired);
      return;
    }
    final picked = await _pick(initial: _toDate ?? from, first: from);
    if (picked == null) return;
    setState(() {
      _toDate = picked;
      _toError = null;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState!.validate();
    setState(() {
      _fromError = _fromDate == null ? AppStrings.fromDateRequired : null;
      _toError = _toDate == null ? AppStrings.toDateRequired : null;
    });
    if (!isFormValid || _fromDate == null || _toDate == null) return;

    final provider = context.read<LeaveProvider>();
    final ok = await provider.applyLeave(
      leaveType: _leaveType,
      fromDate: _fromDate!,
      toDate: _toDate!,
      reason: _reasonController.text,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    AppSnackBar.show(context, provider.actionError ?? AppStrings.leaveApplyFailed, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeaveProvider>();
    final balance = provider.balanceFor(_leaveType);
    final from = _fromDate;
    final to = _toDate;
    final days = (from != null && to != null) ? leaveDaysBetween(from, to) : null;

    return Scaffold(
      appBar: const AppAppBar(title: AppStrings.applyForLeave),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppDropdown<String>(
                  label: AppStrings.leaveType,
                  value: _leaveType,
                  items: {
                    for (final b in provider.balances)
                      b.type: '${b.label}  (${AppStrings.daysRemaining(b.remaining)})',
                  },
                  onChanged: provider.isApplying
                      ? null
                      : (type) => setState(() => _leaveType = type),
                ),
                AppGap.h16,
                AppDateField(
                  label: AppStrings.fromDate,
                  hint: AppStrings.selectDate,
                  date: from,
                  errorText: _fromError,
                  onTap: provider.isApplying ? null : _pickFrom,
                ),
                AppGap.h16,
                AppDateField(
                  label: AppStrings.toDate,
                  hint: AppStrings.selectDate,
                  date: to,
                  errorText: _toError,
                  onTap: provider.isApplying ? null : _pickTo,
                ),
                if (days != null) ...[
                  AppGap.h12,
                  _DaysSummary(days: days, remaining: balance?.remaining),
                ],
                AppGap.h16,
                AppTextField(
                  controller: _reasonController,
                  label: AppStrings.reason,
                  hint: AppStrings.reasonHint,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? AppStrings.reasonRequired : null,
                ),
                AppGap.h24,
                AppButton(
                  label: AppStrings.submitRequest,
                  backgroundColor: AppColors.primary,
                  isLoading: provider.isApplying,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "3 days" chip, turns red when it is more than the remaining balance.
class _DaysSummary extends StatelessWidget {
  final int days;
  final int? remaining;

  const _DaysSummary({required this.days, required this.remaining});

  @override
  Widget build(BuildContext context) {
    final left = remaining;
    final tooMany = left != null && days > left;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tooMany ? AppColors.overdueBg : AppColors.blueBg,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Row(
        children: [
          Icon(
            tooMany ? Icons.warning_amber_rounded : Icons.event_available_outlined,
            size: 18,
            color: tooMany ? AppColors.overdueText : AppColors.blueText,
          ),
          AppGap.w8,
          Expanded(
            child: Text(
              tooMany
                  ? AppStrings.notEnoughLeave(left, 'this leave')
                  : AppStrings.dayCount(days),
              style: AppTextStyles.rowTitle.copyWith(
                color: tooMany ? AppColors.overdueText : AppColors.blueText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
