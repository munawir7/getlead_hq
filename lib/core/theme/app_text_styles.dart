
import 'package:flutter/painting.dart';

import '../constants/app_colors.dart';

abstract final class AppTextStyles {
  static  TextStyle title = TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.dark);
  static  TextStyle titleAccent = TextStyle(fontSize:  30, fontWeight: FontWeight.w800, color: AppColors.dark);
  static  TextStyle subtitle = TextStyle(fontSize: 13, color: AppColors.textMuted,);
  static  TextStyle label = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: AppColors.dark);
    static  TextStyle input = TextStyle(fontSize: 16, color: AppColors.dark);
    static  TextStyle hint = TextStyle(fontSize: 16, color: AppColors.textMuted);
    static  TextStyle button = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
    static  TextStyle error = TextStyle(fontSize: 12, color: AppColors.dark);
    static  TextStyle footerTitle = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.dark);
    static  TextStyle footerSub = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMuted);
    static  TextStyle appBarTitle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
    static  TextStyle dialogTitle = TextStyle(fontSize:  18, fontWeight: FontWeight.w700, color: AppColors.dark);
    static  TextStyle dialogBody = TextStyle(fontSize: 15,color: AppColors.textMuted);

    static const TextStyle pageTitle = TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.dark);
    static const TextStyle pageCount = TextStyle(fontSize: 14, color: AppColors.textMuted);
    static const TextStyle cardLabel = TextStyle(fontSize: 11, fontWeight: FontWeight.w700,letterSpacing: 0.8);
    static const TextStyle cardCount = TextStyle(fontSize: 32);
    static const TextStyle cardCaption = TextStyle(fontSize: 13);

    static const TextStyle taskTitle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.dark
    );

    static const TextStyle sectionTitle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.dark,
    );

    static const TextStyle fieldLabel = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.dark,
    );

    static const TextStyle body = TextStyle(fontSize: 15, color: AppColors.dark);

    static const TextStyle bodyMuted = TextStyle(fontSize: 14, color: AppColors.textMuted);

    static const TextStyle stepLabel = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textMuted,
    );

    static const TextStyle question = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.dark,
    );

    static const TextStyle rowTitle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: AppColors.dark,
    );

    static const TextStyle linkAction = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
    );

    static const TextStyle buttonCompact = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    static const TextStyle taskMeta = TextStyle(
      fontSize: 13,
      color: AppColors.textMuted
    );
    
}