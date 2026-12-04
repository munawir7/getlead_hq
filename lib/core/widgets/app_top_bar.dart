import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_assets.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/widgets/app_initials_avatar.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget{
  final String name;
  final VoidCallback? onAvatarTap;

  const AppTopBar({super.key, required this.name, this.onAvatarTap});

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
          const SizedBox(width: 10),
          const Text.rich(
            TextSpan(
              text: AppStrings.appNameFirst,
              style: AppTextStyles.brand,
              children: [
                TextSpan(text: AppStrings.appNameSecond, style: TextStyle(color: AppColors.primary)),
              ],
            ),
          )
        ],
      ),
      actions: [
        Padding(padding: EdgeInsets.only(right: 16),
        child: InkWell(
          onTap: onAvatarTap,
          customBorder: const CircleBorder(),
          child: AppInitialsAvatar(initials: getInitials(name)),
        ),
        )
      ],
    );
  }
}