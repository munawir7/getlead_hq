import 'dart:async';

import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/network/connectivity_provider.dart';
import 'package:provider/provider.dart';

/// Wraps every screen (MaterialApp.builder). While the phone is offline a
/// dark strip at the top says so; the screen below keeps showing the last
/// loaded data. When the connection comes back, a green "Back online" strip
/// shows for a moment.
class AppOfflineBanner extends StatefulWidget {
  static const Duration backOnlineDuration = Duration(seconds: 2);

  final Widget child;

  const AppOfflineBanner({super.key, required this.child});

  @override
  State<AppOfflineBanner> createState() => _AppOfflineBannerState();
}

class _AppOfflineBannerState extends State<AppOfflineBanner> {
  bool? _wasOnline;
  bool _showBackOnline = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onChange(bool online) {
    final was = _wasOnline;
    _wasOnline = online;
    if (was == false && online) {
      _showBackOnline = true;
      _timer?.cancel();
      _timer = Timer(AppOfflineBanner.backOnlineDuration, () {
        if (mounted) setState(() => _showBackOnline = false);
      });
    } else if (!online) {
      _timer?.cancel();
      _showBackOnline = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = context.select<ConnectivityProvider, bool>((c) => c.isOnline);
    if (online != _wasOnline) _onChange(online);

    final String? text;
    final Color color;
    final IconData icon;
    if (!online) {
      text = AppStrings.offlineBanner;
      color = AppColors.dark;
      icon = Icons.cloud_off_rounded;
    } else if (_showBackOnline) {
      text = AppStrings.backOnline;
      color = AppColors.success;
      icon = Icons.cloud_done_rounded;
    } else {
      return widget.child;
    }

    return Column(
      children: [
        Material(
          color: color,
          child: SafeArea(
            bottom: false,
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.white, size: 18),
                    AppGap.w8,
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // The strip already covers the status bar, so the page must not
        // add that space again.
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: true, child: widget.child),
        ),
      ],
    );
  }
}
