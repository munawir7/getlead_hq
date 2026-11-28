import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_dropdown.dart';
import 'package:getlead_hq/core/widgets/app_text_field.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';

 class AddTaskPage extends StatefulWidget{
    const AddTaskPage({super.key});

    @override  
    State<AddTaskPage>createState()=> _AddTaskPageState();
 }

  class _AddTaskPageState extends State<AddTaskPage> {
    final _formKey = GlobalKey<FormState>();
    final _titleController = TextEditingController();
    final _descriptionController = TextEditingController();

    String _priority = 'normal';
    String _category = 'other';
    DateTime? _dueDate;
    int? _projectId;

    @override  
    void dispose() {
      _titleController.dispose();
      _descriptionController.dispose();
      super.dispose();
    } 

    Future<void> _pickDate() async {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: _dueDate ?? now,
        firstDate: DateTime(now.year -1),
        lastDate: DateTime(now.year + 5),
        );
        if (picked != null) setState(() => _dueDate =picked);
    }

    String _formatDate(DateTime d){
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      return '$day-$month-${d.year}';
    }

    Future<void> _submit() async{
      if (!_formKey.currentState!.validate()) return;

      final ok = await context.read<TasksProvider>().createTask(
        title: _titleController.text, 
        description: _descriptionController.text,
        priority: _priority,
        category: _category,
        dueDate: _dueDate,
        projectId: _projectId,
      );
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: ok ? AppColors.completedBg : AppColors.overdueBg,

          content: Text(
            ok
                ? 'Task created'
                : context.read<TasksProvider>().actionError ??
                    'Could not create task. Please try again.',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ok ? AppColors.completedText : AppColors.overdueText,
            ),
          ))
      );
      if (ok) Navigator.of(context).pop();
    }

    @override  
    Widget build(BuildContext context){
      final isCreating = 
            context.select<TasksProvider, bool>((p) => p.isCreating);

            return Scaffold(
              appBar: const AppAppBar(title: 'Create task'),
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
                          label: 'Title *',
                          hint: 'What needs to be done?',
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                           ? 'Title is required'
                           : null
                          
                          ),
                          const SizedBox(height: 16,),
                          AppTextField(
                            controller: _descriptionController, 
                            label: 'Description',
                            hint:  'Optional details...',
                            maxLines: 3,
                            keyboardType: TextInputType.multiline,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: AppDropdown<String>(
                                  label: 'Priority', 
                                  value: _priority, 
                                  items: const {
                                    'urgent' : 'Urgent',
                                    'high': 'High',
                                    'normal': 'Normal',
                                    'low': 'Low'
                                  }, 
                                  onChanged: (p) => setState(() => _priority = p)
                                  )),
                                  const SizedBox(width: 12,),
                                  Expanded(child: _dueDateField())
                              ],
                            ),
                            const SizedBox(height: 16,),
                            AppDropdown<String>(
                              label: 'Category', 
                              value: _category, 
                              items: const {
                                'sales': 'Sales',
                                'development': 'Development',
                                'support': 'Support',
                                'hr': 'Hr',
                                'finance': 'Finance',
                                'operations': 'Operations',
                                'other': 'Other',
                              }, 
                              onChanged: (c) => setState(() => _category =c),
                            ),
                            const SizedBox(height: 16),
                            AppDropdown<int?>(
                              label: 'Project',
                              value: _projectId,
                              items: const {
                                null: '— None —',
                                1: 'Do Verify',
                                3: 'Getlead V3',
                                4: 'HR - Hiring',
                                2: 'Moms & Wives v2',
                                5: 'Sales - Collections',
                                6: 'Team4fm',
                                },
                                onChanged: (p) => setState(() => _projectId = p),
                                ),
                            const SizedBox(height: 24),
                            AppButton(
                              label: 'Create Task', 
                              isLoading: isCreating,
                              backgroundColor: AppColors.primary,
                              onPressed: _submit)
                      ],
                    )),
                ))
            );
    }
      
       Widget _dueDateField(){
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DUE DATE', style: AppTextStyles.label,),
            const SizedBox(height: 8,),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border)
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(
                      _dueDate == null ? 'Select date' : _formatDate(_dueDate!),
                      style: TextStyle(
                        fontSize: 16,
                        color: _dueDate == null
                        ? AppColors.textMuted
                        : AppColors.dark
                      ),
                    )),
                    const Icon(Icons.calendar_today_outlined, size: 18)
                  ],
                ),
              ),
            )
          ],
        );
       }
  }
