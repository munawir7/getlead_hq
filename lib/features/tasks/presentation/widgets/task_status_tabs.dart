import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';


class TaskStatusTabs extends StatelessWidget {
  final String? selectedStatus;
  final ValueChanged<String?> onChanged;
  final Map<String, int> counts;

  const TaskStatusTabs({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
    required this.counts,
  });

  static const List<(String label, String? value)> _tabs= [
   
    ('Pending', 'pending'),
    ('In Progress','in_progress'),
    ('Blocked', 'blocked'),
    ('Done', 'done')
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _tabs.map((tab){
          final bool isSelected = tab.$2 == selectedStatus;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text('${tab.$1} ${counts[tab.$2] ?? 0}'), 
              selected: isSelected,
              onSelected: (_) => onChanged(tab.$2),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.white : AppColors.textMuted,
              ),
              ),
            );
        }).toList()
      ),
    );
  }
}