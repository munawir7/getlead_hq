import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';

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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),

            ),
            child:const Icon(Icons.bolt, color: AppColors.white, size: 20,),
          ),
          const  SizedBox(width: 10,),
          Text.rich(
            TextSpan(
              text: 'Getlead ',
              style: TextStyle(fontWeight: FontWeight.w700,fontSize: 18),
              children: [
                TextSpan(
                  text: 'HQ',
                  style: TextStyle(color: AppColors.primary),

                )
              ] )
          )
        ],
      ),
      actions: [
        Padding(padding: EdgeInsets.only(right: 16),
        child: InkWell(
          onTap: onAvatarTap,
          customBorder: const CircleBorder(),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              getInitials(name),
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        )
      ],
    );
  }
}