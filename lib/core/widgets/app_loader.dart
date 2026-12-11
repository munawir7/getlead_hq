import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';

class AppLoader extends StatelessWidget {
  final double size;
  final Color color;

  const AppLoader({super.key, this.size = 28, this.color = AppColors.primary});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: AppSizes.loaderStroke, color: color),
    );
  }
}

class AppFullScreenLoader extends StatelessWidget {
  const AppFullScreenLoader({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: AppLoader());
}
