import 'package:flutter/foundation.dart';

/// A [ChangeNotifier] that ignores [notifyListeners] after [dispose].
///
/// Providers are disposed when the session ends (logout or expired login)
/// while a request may still be running; when it finishes, its update must
/// be dropped instead of throwing "used after being disposed".
mixin SafeChangeNotifier on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
