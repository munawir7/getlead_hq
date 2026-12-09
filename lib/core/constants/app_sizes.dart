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
