import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryDark = Color(0xFFB91C1C);
  static const Color dark = Color(0xFF0F172A);
  static const Color darkDisabled = Color(0xB30F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color fieldFill = Color(0xFFF8FAFC);

  /// Web form controls (selects, textareas) are white with a grey border.
  static const Color inputFill = Color(0xFFFFFFFF);

  /// Neutral light grey used by the web for read-only boxes
  /// (task description, comment cards, category chip).
  static const Color mutedSurface = Color(0xFFF3F4F6);
  static const Color border = Color(0xFFE2E8F0);

  /// Skeleton loading: the grey shapes and the light that sweeps over them.
  static const Color skeletonBase = Color(0xFFE9EDF2);
  static const Color skeletonHighlight = Color(0xFFF8FAFC);
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color background = Color(0xFFFFF7F7);
  static const Color gradientStart = Color(0xFFFDECEC);
  static const Color gradientEnd = Color(0xFFEFF9F3);
  // Task priority pills, as on the web task board.
  static const Color priorityUrgentBg = Color(0xFFFEF2F2);
  static const Color priorityUrgentText = Color(0xFFDC2626);
  static const Color priorityHighBg = Color(0xFFFFF7ED);
  static const Color priorityHighText = Color(0xFFC2410C);
  static const Color priorityNormalBg = Color(0xFFEFF6FF);
  static const Color priorityNormalText = Color(0xFF2563EB);
  static const Color priorityLowBg = Color(0xFFF3F4F6);
  static const Color priorityLowText = Color(0xFF6B7280);

  // Initials circle on task cards ("MC").
  static const Color avatarMutedBg = Color(0xFFE5E7EB);
  static const Color avatarMutedText = Color(0xFF4B5563);

  // Faint decorative circles on the login background.
  static const Color loginCirclePink = Color(0x1AE57373);
  static const Color loginCircleGrey = Color(0x0D64748B);
  static const Color shadow = Color(0x14000000);

  /// Floating cards (the top message card): a soft wide shadow plus a
  /// thin close one.
  static const Color shadowFloating = Color(0x1F0F172A);
  static const Color shadowFloatingEdge = Color(0x0D0F172A);
  static const Color white = Colors.white;

  static const Color overdueBg = Color(0xFFFEF0F0);
  static const Color overdueBorder = Color(0xFFF9C9C9);
  static const Color overdueText = Color(0xFF9B1C1C);

  static const Color dueTodayBg = Color(0xFFFEF9E0);
  static const Color dueTodayBorder = Color(0xFFF5E08A);
  static const Color dueTodayText = Color(0xFF92400E);

  static const Color inProgressBg = Color(0xFFEEF4FF);
  static const Color inProgressBorder = Color(0xFFC3D6FA);
  static const Color inProgressText = Color(0xFF1D4ED8);

  static const Color completedBg = Color(0xFFEDFBF2);
  static const Color completedBorder = Color(0xFFB7E8C8);
  static const Color completedText = Color(0xFF166534);

  // Accent tints for info tiles (Staff section)
  static const Color blueBg = Color(0xFFEFF5FF);
  static const Color blueText = Color(0xFF2563EB);
  static const Color greenBg = Color(0xFFEDFBF4);
  static const Color greenText = Color(0xFF16A34A);
  static const Color purpleBg = Color(0xFFF4F2FF);
  static const Color purpleText = Color(0xFF7C3AED);
  static const Color orangeBg = Color(0xFFFFF6EE);
  static const Color orangeText = Color(0xFFEA580C);
  static const Color pinkBg = Color(0xFFFDF2F8);
  static const Color pinkText = Color(0xFFDB2777);
  static const Color tealBg = Color(0xFFEDFAF8);
  static const Color tealText = Color(0xFF0D9488);
  static const Color profileBand = Color(0xFFFDECEC);
  static const Color warningBg = Color(0xFFFFF8E6);
  static const Color warningText = Color(0xFF92400E);

  // Attendance
  static const Color checkIn = Color(0xFF16A34A);
  static const Color present = Color(0xFF22C55E);
  static const Color absent = Color(0xFFEF4444);
  static const Color onLeave = Color(0xFFEAB308);
  static const Color halfDay = Color(0xFFF97316);
  static const Color today = Color(0xFF2563EB);

  // Assets
  static const Color amber = Color(0xFFF59E0B);
}
