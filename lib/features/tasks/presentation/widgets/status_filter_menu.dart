import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../providers/tasks_provider.dart';
import 'task_filter_chip.dart';

class StatusFilterMenu extends StatelessWidget{
  const StatusFilterMenu({super.key});

  static final List<(String label, String value, Color color)> _options= [
    ('pending', 'pending', AppColors.dueTodayText),
    ('In progress', 'in_progress', AppColors.inProgressText),
    ('Blocked', 'blocked', AppColors.overdueText),
    ('Done', 'done', AppColors.completedText),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return MenuAnchor(
         style: const MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.white),
         ),
         menuChildren: _options.map((option){
          return CheckboxMenuButton(
            value: provider.selectedStatuses.contains(option.$2),
            closeOnActivate: false, 
            onChanged: (_) => provider.toggleStatus(option.$2), 
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: option.$3,),
                const SizedBox(width: 8),
                Text(option.$1),
              ],
            ));
         }).toList(),
         builder: (context, controller, _) => TaskFilterChip(
          label: 'Status', 
          icon: Icons.circle_outlined, 
          count: provider.selectedStatuses.length, 
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open()
            )
    );
  }
} 