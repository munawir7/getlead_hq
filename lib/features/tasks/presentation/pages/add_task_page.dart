import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/validators.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/core/widgets/app_text_field.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:provider/provider.dart';

/// "Create task" form. White page, white inputs and normal-case labels,
/// like the web "Create Task" popup.
class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _priority = 'normal';
  String _category = 'other';
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // A new task cannot be due in the past: today is the earliest day.
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TasksProvider>();
    final ok = await provider.createTask(
      title: _titleController.text,
      description: _descriptionController.text,
      priority: _priority,
      category: _category,
      dueDate: _dueDate,
    );
    if (!mounted) return;

    AppSnackBar.show(
      context,
      ok ? AppStrings.taskCreated : provider.actionError ?? AppStrings.taskCreateFailed,
      isError: !ok,
    );
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = context.select<TasksProvider, bool>((p) => p.isCreating);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const AppAppBar(title: AppStrings.createTaskTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _titleController,
                  label: AppStrings.taskTitleLabel,
                  fillColor: AppColors.inputFill,
                  uppercaseLabel: false,
                  hint: AppStrings.taskTitleHint,
                  textInputAction: TextInputAction.next,
                  validator: Validators.taskTitle,
                ),
                AppGap.h16,
                AppTextField(
                  controller: _descriptionController,
                  label: AppStrings.description,
                  fillColor: AppColors.inputFill,
                  uppercaseLabel: false,
                  hint: AppStrings.taskDescriptionHint,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                ),
                AppGap.h16,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppDropdown<String>(
                        label: AppStrings.priority,
                        fillColor: AppColors.inputFill,
                        uppercaseLabel: false,
                        value: _priority,
                        items: TaskLabels.priorityItems,
                        onChanged: (p) => setState(() => _priority = p),
                      ),
                    ),
                    AppGap.w12,
                    Expanded(
                      child: _DueDateField(date: _dueDate, onTap: _pickDate),
                    ),
                  ],
                ),
                AppGap.h16,
                AppDropdown<String>(
                  label: AppStrings.category,
                  fillColor: AppColors.inputFill,
                  uppercaseLabel: false,
                  value: _category,
                  items: TaskLabels.categoryItems,
                  onChanged: (c) => setState(() => _category = c),
                ),
                AppGap.h24,
                AppButton(
                  label: AppStrings.createTaskButton,
                  isLoading: isCreating,
                  backgroundColor: AppColors.primary,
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

/// "Due Date" box that opens the date picker (dd-MM-yyyy, like the web).
class _DueDateField extends StatelessWidget {
  final DateTime? date;
  final VoidCallback onTap;

  const _DueDateField({required this.date, required this.onTap});

  static String _format(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day-$month-${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final value = date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.dueDate, style: AppTextStyles.fieldLabel),
        AppGap.h8,
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radius),
          child: Container(
            height: AppSizes.fieldHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null ? AppStrings.selectDate : _format(value),
                    style: value == null ? AppTextStyles.hint : AppTextStyles.input,
                  ),
                ),
                const Icon(Icons.calendar_today_outlined, size: AppSizes.iconMd),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
