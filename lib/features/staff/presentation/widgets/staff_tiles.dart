import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

/// Rounded square with a tinted background and an icon.
class IconChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final bool circle;

  const IconChip({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.iconChip,
      height: AppSizes.iconChip,
      decoration: BoxDecoration(
        color: background,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Icon(icon, color: color, size: AppSizes.iconSize - 2),
    );
  }
}

/// White card with an icon + title header, used for "Contact Information"
/// and "Personal Information".
class StaffSectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final Widget child;

  const StaffSectionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconChip(icon: icon, color: iconColor, background: iconBackground),
              AppGap.w16,
              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
            ],
          ),
          AppGap.h16,
          child,
        ],
      ),
    );
  }
}

/// Bordered row: round icon, small caps label, bold value.
class StaffInfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;

  const StaffInfoTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconChip(icon: icon, color: iconColor, background: iconBackground, circle: true),
          AppGap.w16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: AppTextStyles.tileLabel),
                AppGap.h4,
                Text(
                  value.trim().isEmpty ? AppStrings.notAvailable : value,
                  style: AppTextStyles.tileValue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tinted tile with a centered icon, label and value
/// ("Employee ID", "Department", ...).
class StaffHighlightTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String label;
  final String value;

  const StaffHighlightTile({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: AppSizes.iconSize),
          AppGap.h8,
          Text(label.toUpperCase(), textAlign: TextAlign.center, style: AppTextStyles.tileLabel),
          AppGap.h4,
          Text(
            value.trim().isEmpty ? AppStrings.notAvailable : value,
            textAlign: TextAlign.center,
            style: AppTextStyles.tileValue,
          ),
        ],
      ),
    );
  }
}

/// Compact quick-action tile for the dashboard:
///
///   ┌────────────────┐
///   │      (📄)      │
///   │ Apply for Leave│
///   └────────────────┘
///
/// The icon sits above the label, so the label gets the full tile width.
/// The label stays on one line and shrinks slightly only when needed, so it
/// is never cut off on small phones or with large system text.
class StaffQuickAction extends StatelessWidget {
  static const double _iconCircle = 36;

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const StaffQuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.rowRadius);

    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _iconCircle,
                height: _iconCircle,
                decoration: const BoxDecoration(
                  color: AppColors.overdueBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              // One line; shrinks a little only if it does not fit, so the
              // whole label is always readable (never cut with "...").
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
