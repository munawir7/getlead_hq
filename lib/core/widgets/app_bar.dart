import 'package:flutter/material.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;

  const AppAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.onBackPressed,
  });

  @override
 
  Widget build(BuildContext context) {
   return AppBar(
    title: Text(title),
    centerTitle: true,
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