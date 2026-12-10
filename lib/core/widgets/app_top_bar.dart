import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_assets.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String name;
  final VoidCallback? onAvatarTap;

  /// Icons shown just before the avatar (e.g. the reminder bell).
  final List<Widget> actions;

  const AppTopBar({super.key, required this.name, this.onAvatarTap, this.actions = const []});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          Image.asset(
            AppAssets.logoMark,
            width: AppSizes.logoSmall,
            height: AppSizes.logoSmall,
            semanticLabel: AppStrings.appName,
            // The name next to it is enough if the image cannot load.
            errorBuilder: (_, _, _) => const SizedBox(width: AppSizes.logoSmall),
          ),
          AppGap.w10,
          const Text.rich(
            TextSpan(
              text: AppStrings.appNameFirst,
              style: AppTextStyles.brand,
              children: [
                TextSpan(
                  text: AppStrings.appNameSecond,
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        ...actions,
        Padding(
          padding: const EdgeInsets.only(right: 16),
          // Long-press / screen readers say what the avatar does.
          child: Tooltip(
            message: AppStrings.accountMenuTooltip,
            child: InkWell(
              onTap: onAvatarTap,
              customBorder: const CircleBorder(),
              // Same initials as everywhere else: "Test User" -> "TU".
              child: AppInitialsAvatar(initials: getWordInitials(name)),
            ),
          ),
        ),
      ],
    );
  }
}
