import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';

class TaskFilterChip extends StatelessWidget{
  final String label;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  const TaskFilterChip({
    super.key,
    required this.label,
    required this.icon,
    required this.count,
    required this.onTap
  });

    
   @override
Widget build(BuildContext context) {
  final bool isActive = count > 0;
  final Color color = isActive ? AppColors.primary : AppColors.textMuted;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.white,
        border: Border.all(
          color: isActive ? AppColors.primary : Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color)),
          if (isActive) ...[
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 9,
              backgroundColor: AppColors.primary,
              child: Text(
                '$count',
                style: const TextStyle(color: AppColors.white, fontSize: 11),
              ),
            ),
          ],
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down, size: 18, color: color),
        ],
      ),
    ),
  );
}
}