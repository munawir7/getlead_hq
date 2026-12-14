import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_bar.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';
import 'package:getlead_hq/features/staff/presentation/views/profile_view.dart';
import 'package:provider/provider.dart';

/// "My profile", opened from the side menu. The same profile as the Staff
/// tab (details, Change PIN, Log out), on its own screen.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<StaffProfileProvider>();
      // Already loaded: refresh quietly so the old details stay on screen.
      provider.load(silent: provider.profile != null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: AppStrings.myProfile),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => context.read<StaffProfileProvider>().load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            children: const [ProfileView()],
          ),
        ),
      ),
    );
  }
}
