import 'package:flutter/material.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:provider/provider.dart';

/// Refreshing a bottom-tab page, by pulling down or by tapping its tab
/// again while it is open (the page scrolls to the top and pulls to
/// refresh by itself).
///
/// A tab page mixes this in and:
/// - gives its tab index ([homeTab]);
/// - implements [refreshTab];
/// - passes [refreshKey] and [handleRefresh] to its RefreshIndicator and
///   [scrollController] to its scroll view.
///
/// Error handling:
/// - a refresh never throws out of here (an unexpected error becomes a
///   readable message);
/// - while one refresh runs, another request is ignored;
/// - when a refresh fails but the old data is still on screen, a red
///   message says why (otherwise the page would look up to date).
mixin HomeTabReselect<T extends StatefulWidget> on State<T> {
  /// This page's index in the bottom bar (see HomeProvider).
  int get homeTab;

  /// Reloads the page. Returns the reason when it failed while the old
  /// data is still shown; null when it worked, or when the page already
  /// shows the error itself.
  Future<String?> refreshTab();

  final GlobalKey<RefreshIndicatorState> refreshKey = GlobalKey<RefreshIndicatorState>();
  final ScrollController scrollController = ScrollController();

  int? _seenReselects;
  bool _refreshing = false;

  /// Pass this to RefreshIndicator.onRefresh.
  Future<void> handleRefresh() async {
    if (_refreshing) return;
    _refreshing = true;
    String? error;
    try {
      error = await refreshTab();
    } catch (e) {
      error = AppException.messageOf(e);
    } finally {
      _refreshing = false;
    }
    if (error != null && mounted) AppSnackBar.show(context, error, isError: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final HomeProvider home;
    try {
      home = Provider.of<HomeProvider>(context);
    } on ProviderNotFoundException {
      return; // The page on its own (tests): no bottom bar.
    }
    final count = home.reselectCount(homeTab);
    final seen = _seenReselects;
    _seenReselects = count;
    if (seen != null && count != seen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshFromTab());
    }
  }

  Future<void> _refreshFromTab() async {
    if (!mounted || _refreshing) return;
    try {
      if (scrollController.hasClients && scrollController.offset > 0) {
        await scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (_) {
      // The page went away while scrolling; still refresh below if possible.
    }
    if (!mounted) return;

    final indicator = refreshKey.currentState;
    if (indicator != null) {
      // Shows the spinner and calls handleRefresh.
      await indicator.show();
    } else {
      // No pull-to-refresh on screen right now: refresh directly.
      await handleRefresh();
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
