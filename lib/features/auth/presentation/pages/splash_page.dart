import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/navigation/app_navigator.dart';
import 'package:getlead_hq/core/constants/app_assets.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';

/// First screen on app start. Opens Home when a login is saved,
/// otherwise the login page.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    final hasSession = await context.read<LoginProvider>().hasSession();
    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(
      hasSession ? AppRoutes.home : AppRoutes.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Only on screen while the saved login is read (a moment), so the
    // logo is shown instead of a spinner.
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Image.asset(
          AppAssets.logoFull,
          width: AppSizes.loginLogoWidth,
          semanticLabel: AppStrings.appName,
          errorBuilder: (_, _, _) => const Text(AppStrings.appName, style: AppTextStyles.pageTitle),
        ),
      ),
    );
  }
}
