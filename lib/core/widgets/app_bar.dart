import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// App bar for pages opened on top of Home (Task details, Create task,
/// New report, Apply for leave...). One look everywhere: white bar,
/// centred bold title, back arrow.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;

  /// Bar colour: white by default; null keeps the theme colour.
  final Color? backgroundColor;

  /// Bold title (the default).
  final bool boldTitle;

  const AppAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.onBackPressed,
    this.backgroundColor = AppColors.white,
    this.boldTitle = true,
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
              icon: const Icon(Icons.arrow_back_ios_new),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      actions: actions,
    );
  }
}
