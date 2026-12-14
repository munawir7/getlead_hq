import 'package:flutter/painting.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';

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

  // ---- Weights only (take the colour and size of where they are used) ----
  static const TextStyle semiBold = TextStyle(fontWeight: FontWeight.w600);
  static const TextStyle bold = TextStyle(fontWeight: FontWeight.w700);

  // ---- Small labels ----
  /// Small grey caps-free label (calendar weekdays, Staff section tabs).
  static const TextStyle smallLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
  );

  /// Chart axis numbers and months.
  static const TextStyle chartAxis = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
  );

  /// White text in a chart tooltip.
  static const TextStyle chartTooltip = TextStyle(
    color: AppColors.white,
    fontWeight: FontWeight.w600,
    fontSize: 12,
  );

  // ---- Chips ----
  static const TextStyle chipLabel = TextStyle(fontWeight: FontWeight.w600, color: AppColors.dark);
  static const TextStyle chipLabelSelected = TextStyle(
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  // ---- Messages ----
  static const TextStyle offlineBanner = TextStyle(
    color: AppColors.white,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle errorFallback = TextStyle(
    fontSize: 14,
    color: AppColors.textMuted,
    decoration: TextDecoration.none,
  );
  static const TextStyle snackSuccess = TextStyle(
    fontWeight: FontWeight.w600,
    color: AppColors.completedText,
  );
  static const TextStyle snackError = TextStyle(
    fontWeight: FontWeight.w600,
    color: AppColors.overdueText,
  );

  /// The top message card: bold title, then the message (grey under a
  /// title, dark and semi-bold on its own).
  static const TextStyle topCardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );
  static const TextStyle topCardMessage = TextStyle(
    fontSize: 13,
    height: 1.35,
    color: AppColors.textMuted,
  );
  static const TextStyle topCardMessageOnly = TextStyle(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: AppColors.dark,
  );

  // ---- Specific places ----
  /// Red second half of "Getlead HQ" in the top bar.
  static const TextStyle brandAccent = TextStyle(color: AppColors.primary);

  /// One digit in a PIN box.
  static const TextStyle pinDigit = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1,
    color: AppColors.dark,
  );

  /// The reminder time wheel.
  static const TextStyle timeWheel = TextStyle(fontSize: 21, color: AppColors.dark);

  /// A day number in the attendance calendar (colour / weight by state).
  static const TextStyle calendarDay = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.dark,
  );

  /// Staff quick action label ("Apply for Leave").
  static const TextStyle quickAction = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.dark,
  );

  /// Big number on an asset summary tile.
  static const TextStyle assetStat = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.dark,
  );

  // ---- Emoji ----
  static const TextStyle emojiLarge = TextStyle(fontSize: AppSizes.emojiLarge);
  static const TextStyle emojiMedium = TextStyle(fontSize: AppSizes.emojiMedium);
  static const TextStyle emojiTitle = TextStyle(fontSize: AppSizes.emojiTitle);
  static const TextStyle emojiIcon = TextStyle(fontSize: AppSizes.iconSize);
  static const TextStyle emojiSmall = TextStyle(fontSize: AppSizes.emojiSmall);
  static const TextStyle flag = TextStyle(fontSize: AppSizes.iconLg);
  static const TextStyle flagLarge = TextStyle(fontSize: AppSizes.iconXl);
}
