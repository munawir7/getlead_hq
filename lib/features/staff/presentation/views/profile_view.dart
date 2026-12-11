import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_error_view.dart';
import 'package:getlead_hq/core/widgets/app_two_column_grid.dart';
import 'package:getlead_hq/features/auth/presentation/confirm_logout.dart';
import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/change_pin_dialog.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_skeletons.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/staff_tiles.dart';
import 'package:provider/provider.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffProfileProvider>();
    final profile = provider.profile;

    if (provider.isLoading && profile == null) {
      return const StaffSkeleton(StaffSkeletonLayout.profile);
    }
    final error = provider.error;
    if (error != null && profile == null) {
      return AppErrorView(message: error, onRetry: provider.load);
    }
    if (profile == null) return const SizedBox.shrink();

    return Column(
      children: [
        _ProfileHeaderCard(profile: profile),
        AppGap.h16,
        StaffSectionCard(
          icon: Icons.mail_outline,
          iconColor: AppColors.blueText,
          iconBackground: AppColors.blueBg,
          title: AppStrings.contactInformation,
          child: Column(
            children: [
              StaffInfoTile(
                icon: Icons.mail_outline,
                iconColor: AppColors.blueText,
                iconBackground: AppColors.blueBg,
                label: AppStrings.emailAddress,
                value: profile.email,
              ),
              AppGap.h12,
              StaffInfoTile(
                icon: Icons.phone_outlined,
                iconColor: AppColors.greenText,
                iconBackground: AppColors.greenBg,
                label: AppStrings.phoneNumber,
                value: profile.phone,
              ),
            ],
          ),
        ),
        AppGap.h16,
        StaffSectionCard(
          icon: Icons.person_outline,
          iconColor: AppColors.purpleText,
          iconBackground: AppColors.purpleBg,
          title: AppStrings.personalInformation,
          child: Column(
            children: [
              StaffInfoTile(
                icon: Icons.person_outline,
                iconColor: AppColors.pinkText,
                iconBackground: AppColors.pinkBg,
                label: AppStrings.fullName,
                value: profile.name,
              ),
              AppGap.h12,
              StaffInfoTile(
                icon: Icons.cake_outlined,
                iconColor: AppColors.orangeText,
                iconBackground: AppColors.orangeBg,
                label: AppStrings.dateOfBirth,
                value: _date(profile.dateOfBirth),
              ),
              AppGap.h12,
              StaffInfoTile(
                icon: Icons.wc_outlined,
                iconColor: AppColors.blueText,
                iconBackground: AppColors.blueBg,
                label: AppStrings.gender,
                value: profile.gender,
              ),
              AppGap.h12,
              StaffInfoTile(
                icon: Icons.calendar_today_outlined,
                iconColor: AppColors.blueText,
                iconBackground: AppColors.blueBg,
                label: AppStrings.dateOfJoining,
                value: _date(profile.joinedDate),
              ),
            ],
          ),
        ),
        AppGap.h16,
        // Easy to find (the top-bar avatar does the same).
        SizedBox(
          width: double.infinity,
          child: AppSecondaryButton(
            label: AppStrings.logout,
            leadingIcon: Icons.logout_rounded,
            onPressed: () => confirmLogout(context),
          ),
        ),
      ],
    );
  }
}

/// "01 Oct 2026" like the web profile, or '' (shown as "Not available").
String _date(DateTime? date) => date == null ? '' : formatMediumDate(date);

class _ProfileHeaderCard extends StatelessWidget {
  final StaffProfileEntity profile;

  const _ProfileHeaderCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    const avatar = AppSizes.avatarLarge;
    const band = AppSizes.profileBandHeight;
    final designation = formatRole(profile.designation);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: band,
                decoration: const BoxDecoration(
                  color: AppColors.profileBand,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.sectionCardRadius),
                  ),
                ),
              ),
              Positioned(
                left: AppSizes.sectionCardPadding,
                top: band - avatar / 2,
                child: Container(
                  width: avatar,
                  height: avatar,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: AppSizes.avatarRing),
                  ),
                  child: const Icon(Icons.person_outline, color: AppColors.white, size: avatar / 2),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.sectionCardPadding,
              avatar / 2 + AppSpacing.s12,
              AppSizes.sectionCardPadding,
              AppSizes.sectionCardPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: AppTextStyles.profileName),
                if (designation.isNotEmpty) ...[
                  AppGap.h4,
                  Row(
                    children: [
                      const Icon(
                        Icons.work_outline,
                        size: AppSizes.iconSm,
                        color: AppColors.textMuted,
                      ),
                      AppGap.w8,
                      Expanded(child: Text(designation, style: AppTextStyles.bodyMuted)),
                    ],
                  ),
                ],
                AppGap.h16,
                // Web: next to the name. Phone: full width under it.
                SizedBox(
                  width: double.infinity,
                  child: AppSecondaryButton(
                    label: AppStrings.changePin,
                    leadingIcon: Icons.lock_outline,
                    onPressed: () => showChangePinDialog(context),
                  ),
                ),
                AppGap.h16,
                AppTwoColumnGrid(
                  children: [
                    StaffHighlightTile(
                      icon: Icons.badge_outlined,
                      color: AppColors.blueText,
                      background: AppColors.blueBg,
                      label: AppStrings.employeeId,
                      value: profile.employeeId,
                    ),
                    StaffHighlightTile(
                      icon: Icons.view_week_outlined,
                      color: AppColors.greenText,
                      background: AppColors.greenBg,
                      label: AppStrings.department,
                      value: profile.department,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
