import 'package:getlead_hq/features/push/domain/push_message.dart';

/// Receives push notifications for the logged-in staff member.
abstract class PushService {
  /// Asks for notification permission, starts listening and reports the
  /// phone's push token ([onToken], again whenever it changes).
  /// [onOpen] runs when the user taps a notification, including the one
  /// that opened the app.
  Future<void> start({
    required void Function(PushMessage message) onOpen,
    required void Function(String token) onToken,
  });

  /// Stops listening and deletes this phone's token, so the next person
  /// who logs in on this phone does not receive the previous person's
  /// notifications.
  Future<void> stop();
}
