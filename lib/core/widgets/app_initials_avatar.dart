import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Round avatar with initials ("MC") centred exactly in the circle.
///
/// A plain CircleAvatar + Text sits a little off-centre, because the font
/// adds extra space above and below the letters. Here the line height is
/// the font size and that extra space is spread evenly, so the letters
/// are in the true middle.
class AppInitialsAvatar extends StatelessWidget {
  final String initials;
  final double radius;
  final double fontSize;
  final Color backgroundColor;
  final Color textColor;

  const AppInitialsAvatar({
    super.key,
    required this.initials,
    this.radius = 18,
    this.fontSize = 12,
    this.backgroundColor = AppColors.primary,
    this.textColor = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Text(
        initials,
        maxLines: 1,
        textAlign: TextAlign.center,
        // Keep the letters the same size even with large system text,
        // so they always fit inside the circle.
        textScaler: TextScaler.noScaling,
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: false,
          applyHeightToLastDescent: false,
          leadingDistribution: TextLeadingDistribution.even,
        ),
        style: AppTextStyles.avatarInitials.copyWith(
          color: textColor,
          fontSize: fontSize,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
    );
  }
}
