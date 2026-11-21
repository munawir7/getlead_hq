import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';

class AppSearchField extends StatelessWidget{
  final String hintText;
  final ValueChanged<String> onChanged;

  const AppSearchField({
    super.key,
    required this.onChanged,
    this.hintText = 'Search'
  });
  @override
  Widget build(BuildContext context) {
   return TextField(
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: AppColors.textMuted),
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      )
    ),
   );
  }
}