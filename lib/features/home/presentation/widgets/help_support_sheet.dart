import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_config.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/link_launcher.dart';
import 'package:getlead_hq/core/widgets/app_version_text.dart';

/// Help & support, from the side menu:
///
///   Help & support
///   Questions about your tasks, reports, leave or account? ...
///   (🌐) Website              www.getleadcrm.com  ↗
///   (🛡) Privacy policy       How we use your information  ↗
///   (ⓘ) App version          1.0.2 (3)
class HelpSupportSheet extends StatelessWidget {
  const HelpSupportSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.sectionCardRadius)),
      ),
      builder: (_) => const HelpSupportSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.pagePadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.helpSupport, style: AppTextStyles.sectionTitle),
            AppGap.h8,
            const Text(AppStrings.helpSupportMessage, style: AppTextStyles.bodyMuted),
            AppGap.h16,
            _HelpRow(
              icon: Icons.language_rounded,
              iconColor: AppColors.blueText,
              iconBackground: AppColors.blueBg,
              label: AppStrings.websiteLabel,
              value: const Text(AppStrings.websiteHost, style: AppTextStyles.bodyStrong),
              trailing: const Icon(
                Icons.open_in_new_rounded,
                size: AppSizes.iconMd,
                color: AppColors.textMuted,
              ),
              onTap: () => openExternalLink(context, AppConfig.websiteUrl),
            ),
            AppGap.h12,
            _HelpRow(
              icon: Icons.privacy_tip_outlined,
              iconColor: AppColors.greenText,
              iconBackground: AppColors.greenBg,
              label: AppStrings.privacyPolicyLabel,
              value: const Text(AppStrings.privacyPolicyValue, style: AppTextStyles.bodyStrong),
              trailing: const Icon(
                Icons.open_in_new_rounded,
                size: AppSizes.iconMd,
                color: AppColors.textMuted,
              ),
              onTap: () => openExternalLink(context, AppConfig.privacyPolicyUrl),
            ),
            AppGap.h12,
            const _HelpRow(
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.purpleText,
              iconBackground: AppColors.purpleBg,
              label: AppStrings.appVersionLabel,
              value: AppVersionText(style: AppTextStyles.bodyStrong, numberOnly: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final Widget value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _HelpRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Material(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(AppSizes.rowRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Row(
            children: [
              Container(
                width: AppSizes.iconChip,
                height: AppSizes.iconChip,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(icon, color: iconColor, size: AppSizes.iconLg),
              ),
              AppGap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.taskMeta),
                    AppGap.h2,
                    value,
                  ],
                ),
              ),
              if (trailing != null) ...[AppGap.w8, trailing],
            ],
          ),
        ),
      ),
    );
  }
}
