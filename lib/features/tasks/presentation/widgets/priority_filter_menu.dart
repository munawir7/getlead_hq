import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../providers/tasks_provider.dart';
import 'task_filter_chip.dart';

 
  class PriorityFilterMenu extends StatelessWidget {
    const PriorityFilterMenu({super.key});

    static const List<(String label, String value)> _options =[
      ('Urgent', 'urgent'),
      ('High', 'high'),
      ('Normal', 'normal'),
      ('Low', 'low')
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
          value: provider.selectedPriorities.contains(option.$2),
          closeOnActivate: false, 
          onChanged: (_) => provider.togglePriority(option.$2), 
          child: Text(option.$1));
      }).toList(),
      builder: (context, controller, _) => TaskFilterChip(
        label: 'Priority', 
        icon: Icons.flag_outlined, 
        count: provider.selectedPriorities.length, 
        onTap: () => 
                controller.isOpen ? controller.close() : controller.open(),
        ),
    );
  }
      }