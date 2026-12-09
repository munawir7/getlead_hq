import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/task_labels.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_filter_chip.dart';
import 'package:getlead_hq/features/tasks/presentation/widgets/task_status_column.dart';
import 'package:provider/provider.dart';

/// "Status" chip that opens a menu of status check boxes. The dots use
/// the board column colours, so each status looks the same everywhere.
class StatusFilterMenu extends StatelessWidget {
  const StatusFilterMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return MenuAnchor(
      style: const MenuStyle(backgroundColor: WidgetStatePropertyAll(AppColors.white)),
      menuChildren: [
        for (final status in TaskStatus.values)
          CheckboxMenuButton(
            value: provider.selectedStatuses.contains(status.apiValue),
            closeOnActivate: false,
            onChanged: (_) => provider.toggleStatus(status.apiValue),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: status.dotColor),
                AppGap.w8,
                Text(TaskLabels.status(status)),
              ],
            ),
          ),
      ],
      builder: (context, controller, _) => TaskFilterChip(
        label: AppStrings.status,
        icon: Icons.circle_outlined,
        count: provider.selectedStatuses.length,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
