import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:getlead_hq/features/push/domain/push_message.dart';
import 'package:getlead_hq/features/push/domain/push_service.dart';
import 'package:provider/provider.dart';

/// Push notifications for one login session: started on Home, stopped
/// when the session ends (logout or expired login).
///
/// Never throws: if Firebase is not available (no Google Play services,
/// widget tests), the app works as before without push.
class PushController {
  final PushService _service;

  /// Opens the part of the app a tapped notification points to.
  final void Function(PushTarget target) onOpen;

  bool _started = false;

  PushController(this._service, {required this.onOpen});

  /// The controller, or null where it is not provided (screens in tests).
  static PushController? maybeOf(BuildContext context) {
    try {
      return context.read<PushController>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _service.start(onOpen: (message) => onOpen(message.target), onToken: _onToken);
    } catch (_) {
      _started = false;
    }
  }

  /// TODO(backend): send the token to the HQ server once it has an API for
  /// it (for example POST /device-token), so it can send notifications to
  /// this staff member. Until then it is printed in debug builds only, for
  /// test messages from the Firebase console.
  void _onToken(String token) {
    if (kDebugMode) debugPrint('FCM token: $token');
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    try {
      await _service.stop();
    } catch (_) {
      // Nothing to clean up.
    }
  }
}
