import 'package:flutter/material.dart';

class AppBadge extends StatelessWidget{
  final String label;
  final Color background;
  final Color border;
  final Color textColor;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.label,
    required this.background,
    required this.border,
    required this.textColor,
    this.icon

  });

  @override
  Widget build(BuildContext context) {
   return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4,)
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor
          ),
        )
      ],
    ),
   );
  }
}