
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
}