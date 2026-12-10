import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The app's one flutter_local_notifications setup.
///
/// The plugin keeps a single "notification tapped" callback for the whole
/// app, so features don't initialise it themselves: they call
/// [ensureInitialized] and register a tap handler for their own payloads
/// (the daily report reminder, push notifications shown in the foreground).
abstract final class LocalNotifications {
  static final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();

  /// Tap handlers by payload prefix ("daily_report", "push:").
  static final Map<String, void Function(String payload)> _handlers = {};

  static Future<void>? _initializing;

  /// Initialises the plugin once (later calls wait for the first one).
  static Future<void> ensureInitialized() => _initializing ??= _initialize();

  static Future<void> _initialize() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked when a feature needs it, not at start.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => _route(response.payload),
    );
  }

  /// Calls [handler] when a notification whose payload starts with
  /// [prefix] is tapped while the app is running.
  static void onTap(String prefix, void Function(String payload) handler) =>
      _handlers[prefix] = handler;

  static void _route(String? payload) {
    if (payload == null) return;
    for (final entry in _handlers.entries) {
      if (payload.startsWith(entry.key)) {
        entry.value(payload);
        return;
      }
    }
  }
}
