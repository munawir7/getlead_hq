import 'package:flutter/material.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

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
      hintStyle: AppTextStyles.bodyMuted,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      )
    ),
   );
  }
}