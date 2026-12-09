import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_filter_chip.dart';
import 'package:provider/provider.dart';

/// "Priority" chip that opens a menu of priority check boxes.
class PriorityFilterMenu extends StatelessWidget {
  const PriorityFilterMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return MenuAnchor(
      style: const MenuStyle(backgroundColor: WidgetStatePropertyAll(AppColors.white)),
      menuChildren: [
        for (final priority in TaskLabels.priorities)
          CheckboxMenuButton(
            value: provider.selectedPriorities.contains(priority),
            closeOnActivate: false,
            onChanged: (_) => provider.togglePriority(priority),
            child: Text(TaskLabels.priority(priority)),
          ),
      ],
      builder: (context, controller, _) => TaskFilterChip(
        label: AppStrings.priority,
        icon: Icons.flag_outlined,
        count: provider.selectedPriorities.length,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
