import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;

  /// Optional bar colour; null keeps the theme default.
  final Color? backgroundColor;

  /// Bold title (for example "New report").
  final bool boldTitle;

  const AppAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.onBackPressed,
    this.backgroundColor,
    this.boldTitle = false,
  });

  @override
 
  Widget build(BuildContext context) {
   return AppBar(
    title: Text(title, style: boldTitle ? AppTextStyles.appBarTitle : null),
    centerTitle: true,
    backgroundColor: backgroundColor,
    // Stops Material 3 from tinting the bar when content scrolls under it.
    surfaceTintColor: backgroundColor == null ? null : Colors.transparent,
    scrolledUnderElevation: backgroundColor == null ? null : 0,
    automaticallyImplyLeading: false,
    leading: showBackButton
       ? IconButton(
        icon: Icon(Icons.arrow_back_ios_new),
        onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
        )
        : null,
        actions: actions
   );
  }
}