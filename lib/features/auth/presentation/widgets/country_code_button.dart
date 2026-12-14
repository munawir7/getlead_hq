import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// The start of the mobile field: "🇮🇳 +91 ▾ │". Tap to change country.
class CountryCodeButton extends StatelessWidget {
  final CountryCode country;
  final VoidCallback onTap;

  const CountryCodeButton({super.key, required this.country, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppStrings.countryCodeTooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppSizes.radius)),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.s14, right: AppSpacing.s4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(country.flag, style: AppTextStyles.flag),
              AppGap.w6,
              Text(country.displayCode, style: AppTextStyles.input),
              const Icon(
                Icons.arrow_drop_down_rounded,
                color: AppColors.textMuted,
                size: AppSizes.iconXl,
              ),
              AppGap.w4,
              Container(
                width: AppSizes.divider,
                height: AppSizes.prefixDivider,
                color: AppColors.border,
              ),
              AppGap.w4,
            ],
          ),
        ),
      ),
    );
  }
}
