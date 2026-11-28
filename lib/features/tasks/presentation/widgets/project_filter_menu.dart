import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/task_projects.dart';
import '../providers/tasks_provider.dart';
import 'task_filter_chip.dart';

/// "Project" chip with a checkbox list, like the web My Tasks filter.
class ProjectFilterMenu extends StatelessWidget {
  const ProjectFilterMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return MenuAnchor(
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.white),
      ),
      menuChildren: [
        for (final project in TaskProjects.all.entries)
          CheckboxMenuButton(
            value: provider.selectedProjects.contains(project.key),
            closeOnActivate: false,
            onChanged: (_) => provider.toggleProject(project.key),
            child: Text(project.value),
          ),
      ],
      builder: (context, controller, _) => TaskFilterChip(
        label: 'Project',
        icon: Icons.folder_outlined,
        count: provider.selectedProjects.length,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
