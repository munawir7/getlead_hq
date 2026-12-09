import 'package:flutter/painting.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';

abstract final class AppTextStyles {
  static const TextStyle title = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: AppColors.dark,
  );
  static const TextStyle brandLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle brand = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle avatarInitials = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static const TextStyle titleAccent = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: AppColors.dark,
  );
  static const TextStyle subtitle = TextStyle(fontSize: 13, color: AppColors.textMuted);
  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AppColors.dark,
  );
  static const TextStyle input = TextStyle(fontSize: 16, color: AppColors.dark);
  static const TextStyle hint = TextStyle(fontSize: 16, color: AppColors.textMuted);
  static const TextStyle button = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
  static const TextStyle error = TextStyle(fontSize: 12, color: AppColors.dark);
  static const TextStyle footerTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle footerSub = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
  );
  static const TextStyle appBarTitle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
  static const TextStyle dialogTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle dialogBody = TextStyle(fontSize: 15, color: AppColors.textMuted);

  static const TextStyle pageTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle pageCount = TextStyle(fontSize: 14, color: AppColors.textMuted);
  static const TextStyle cardLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );
  static const TextStyle cardCount = TextStyle(fontSize: 32);
  static const TextStyle cardCaption = TextStyle(fontSize: 13);

  static const TextStyle taskTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.dark,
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

  static const TextStyle badge = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);

  static const TextStyle bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
    color: AppColors.primary,
  );

  static const TextStyle tileLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: AppColors.textMuted,
  );

  static const TextStyle tileValue = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );

  static const TextStyle profileName = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );

  static const TextStyle statValue = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );

  static const TextStyle statTotal = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
  );

  static const TextStyle buttonCompact = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  static const TextStyle taskMeta = TextStyle(fontSize: 13, color: AppColors.textMuted);

  // Task details
  static const TextStyle taskDetailTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
    height: 1.3,
  );
  static const TextStyle detailLabel = TextStyle(fontSize: 13, color: AppColors.textMuted);
  static const TextStyle detailValue = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.dark,
  );
  static const TextStyle readable = TextStyle(fontSize: 15, color: AppColors.dark, height: 1.5);
}
