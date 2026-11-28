import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/navigation/app_navigator.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';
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
    return const Scaffold(body: AppFullScreenLoader());
  }
}
