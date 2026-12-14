import 'package:flutter/widgets.dart';

abstract final class AppSizes {
  static const double pagePadding = 24;
  static const double radius = 14;
  static const double buttonHeight = 56;
  static const double pinBox = 56;
  static const double cardMaxWidth = 420;
  static const double cardPadding = 14;
  static const double gridSpacing = 12;
  static const double cardAspectRatio = 1.3;

  static const double sectionCardPadding = 20;
  static const double sectionCardRadius = 18;
  static const double rowRadius = 12;
  static const double compactButtonHeight = 48;
  static const double progressHeight = 6;
  static const double emojiLarge = 52;
  static const double emojiMedium = 40;
  static const double emojiSmall = 16;
  static const double iconSize = 22;
  static const double iconChip = 40;
  static const double avatarLarge = 76;
  static const double profileBandHeight = 64;
  static const double calendarDay = 34;
  static const double logoLarge = 72;
  static const double logoSmall = 36;
  static const double pageSizeDropdownWidth = 96;

  /// About half the card width, like the web login logo.
  static const double loginLogoWidth = 180;
  static const double loginCardRadius = 24;
  static const double loginCardPadding = 24;
  static const double loginOuterPadding = 16;
  static const double avatarSmall = 36;
  static const double legendDot = 10;

  // Icon sizes
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 18;
  static const double iconLg = 20;
  static const double iconXl = 24;
  static const double icon2xl = 28;
  static const double iconHero = 34;

  // Corner radii (besides [radius], [rowRadius] and [sectionCardRadius])
  static const double radiusXs = 2;
  static const double radiusBar = 3;
  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 20;

  // Lines and borders
  static const double divider = 1;
  static const double borderThick = 2;
  static const double avatarRing = 4;
  static const double accentBar = 4;
  static const double loaderStroke = 2.5;

  // Boxes and circles
  static const double badgeDot = 6;
  static const double iconBoxSm = 30;
  static const double iconCircle = 36;
  static const double iconBoxMd = 44;
  static const double iconBoxLg = 56;
  static const double emptyStateIcon = 60;
  static const double emptyStateIconLg = 72;
  static const double fieldHeight = 52;
  static const double prefixDivider = 24;
  static const double sheetHeightFactor = 0.75;
  static const double avatarRadiusSm = 15;
  static const double avatarRadiusLg = 26;
  static const double avatarFontSm = 11;
  static const double avatarFontLg = 16;
  static const double emojiTitle = 26;

  // Loading placeholders (skeletons)
  static const double skeletonTextSm = 10;
  static const double skeletonPill = 20;
  static const double skeletonTiny = 28;
  static const double skeletonBarRadius = 4;
  static const double skeletonText = 14;
  static const double skeletonTextLg = 16;
  static const double skeletonNumber = 22;
  static const double skeletonRow = 64;
  static const double skeletonChart = 140;
  static const double skeletonShort = 56;
  static const double skeletonMedium = 100;
  static const double skeletonLong = 140;
  static const double skeletonWide = 180;
}

/// The spacing scale for padding and margins. Use these instead of typing
/// numbers in EdgeInsets, so spacing stays consistent on every screen:
/// `EdgeInsets.all(AppSpacing.s16)`.
abstract final class AppSpacing {
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s5 = 5;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s36 = 36;
}

/// Fixed spaces between widgets. Use these instead of typing
/// `SizedBox(height: 16)`, so spacing stays the same on every screen.
abstract final class AppGap {
  // Vertical
  static const SizedBox h2 = SizedBox(height: 2);
  static const SizedBox h4 = SizedBox(height: 4);
  static const SizedBox h6 = SizedBox(height: 6);
  static const SizedBox h8 = SizedBox(height: 8);
  static const SizedBox h12 = SizedBox(height: 12);
  static const SizedBox h14 = SizedBox(height: 14);
  static const SizedBox h16 = SizedBox(height: 16);
  static const SizedBox h24 = SizedBox(height: 24);
  static const SizedBox h32 = SizedBox(height: 32);

  // Horizontal
  static const SizedBox w2 = SizedBox(width: 2);
  static const SizedBox w4 = SizedBox(width: 4);
  static const SizedBox w6 = SizedBox(width: 6);
  static const SizedBox w8 = SizedBox(width: 8);
  static const SizedBox w10 = SizedBox(width: 10);
  static const SizedBox w12 = SizedBox(width: 12);
  static const SizedBox w16 = SizedBox(width: 16);
}
