import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:provider/provider.dart';

/// Side menu, opened from the ☰ button or the avatar in the top bar:
///
///   (TU)  Test User
///         Staff
///   ─────────────────
///   TASKS
///   ✓  Done tasks              12
///
///   ─────────────────
///   ⎋  Log out
///   Getlead Analytics Pvt Ltd
///
/// The actions are callbacks from the Home page, which closes the menu
/// first and then runs them with its own context.
class HomeDrawer extends StatelessWidget {
  final VoidCallback onDoneTasks;
  final VoidCallback onLogout;

  const HomeDrawer({super.key, required this.onDoneTasks, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final tasks = context.watch<TasksProvider>();

    return Drawer(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(name: home.staffName, role: formatRole(home.staffRole)),
          AppGap.h16,
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            child: Text(AppStrings.menuTasksSection, style: AppTextStyles.label),
          ),
          AppGap.h8,
          _MenuItem(
            icon: Icons.task_alt_rounded,
            label: AppStrings.doneTasksTitle,
            count: tasks.hasLoaded ? tasks.doneCount : null,
            onTap: onDoneTasks,
          ),
          const Spacer(),
          const Divider(color: AppColors.border, height: AppSizes.divider),
          SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppGap.h8,
                _MenuItem(
                  icon: Icons.logout_rounded,
                  label: AppStrings.logout,
                  color: AppColors.error,
                  onTap: onLogout,
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s24,
                    AppSpacing.s8,
                    AppSpacing.s24,
                    AppSpacing.s16,
                  ),
                  child: Text(AppStrings.company, style: AppTextStyles.taskMeta),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Initials, name and role on the soft brand gradient.
class _Header extends StatelessWidget {
  final String name;
  final String role;

  const _Header({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s24,
            AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s24,
          ),
          child: Row(
            children: [
              AppInitialsAvatar(
                initials: getWordInitials(name),
                radius: AppSizes.avatarRadiusLg,
                fontSize: AppSizes.avatarFontLg,
              ),
              AppGap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sectionTitle,
                    ),
                    if (role.isNotEmpty) ...[AppGap.h2, Text(role, style: AppTextStyles.bodyMuted)],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of the menu, with an optional count on the right.
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final Color color;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.color = AppColors.dark,
  });

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(label, style: AppTextStyles.bodyStrong.copyWith(color: color)),
        trailing: count == null
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s10,
                  vertical: AppSpacing.s3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.completedBg,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.completedText),
                ),
              ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rowRadius)),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      ),
    );
  }
}
