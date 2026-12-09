import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'package:getlead_hq/core/session/safe_change_notifier.dart';

/// Whether the phone has a network connection (Wi-Fi, mobile data,
/// ethernet...). Drives the offline banner.
///
/// It knows about the connection, not the internet behind it: a Wi-Fi with
/// no internet counts as online (requests then fail with their own message).
/// If the check itself fails, the app assumes online.
class ConnectivityProvider extends ChangeNotifier with SafeChangeNotifier {
  StreamSubscription<bool>? _subscription;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  /// [changes] and [check] are for tests; by default they come from
  /// connectivity_plus.
  ConnectivityProvider({Stream<bool>? changes, Future<bool> Function()? check}) {
    final connectivity = (changes == null || check == null) ? Connectivity() : null;
    final stream = changes ?? connectivity!.onConnectivityChanged.map(_hasNetwork);
    final first = check ?? () async => _hasNetwork(await connectivity!.checkConnectivity());

    try {
      _subscription = stream.listen(_update, onError: (Object _) {});
    } catch (_) {
      // No connectivity plugin (tests): stay "online".
    }
    first().then(_update, onError: (Object _) {});
  }

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  void _update(bool online) {
    if (online == _isOnline) return;
    _isOnline = online;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
