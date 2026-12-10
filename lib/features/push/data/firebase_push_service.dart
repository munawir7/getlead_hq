import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/notifications/local_notifications.dart';
import 'package:getlead_hq/features/push/domain/push_message.dart';
import 'package:getlead_hq/features/push/domain/push_service.dart';

/// Push notifications through Firebase Cloud Messaging (project
/// "getlead-hq-app", see android/app/google-services.json).
///
/// - App closed / in the background: Android shows the notification itself.
/// - App open: Android does not, so it is shown here as a local
///   notification on the "Getlead HQ updates" channel.
///
/// Uses the classic FCM registration token (getToken / onTokenRefresh /
/// deleteToken): it works with the Firebase console test messages and the
/// FCM HTTP v1 send API. firebase_messaging 17 marks it deprecated in
/// favour of register() / onRegistered (a "direct-send" installation ID);
/// switch once the backend sends that way.
class FirebasePushService implements PushService {
  static const String _payloadPrefix = 'push:';

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'getlead_updates',
    AppStrings.pushChannelName,
    description: AppStrings.pushChannelDescription,
    importance: Importance.high,
  );

  final List<StreamSubscription<Object?>> _subscriptions = [];
  int _nextId = 2000; // reminder ids are below this

  // Created on first use, so building the service never touches Firebase.
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<void> start({
    required void Function(PushMessage message) onOpen,
    required void Function(String token) onToken,
  }) async {
    await _fcm.requestPermission();

    await LocalNotifications.ensureInitialized();
    await LocalNotifications.plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    LocalNotifications.onTap(_payloadPrefix, (payload) {
      final data = jsonDecode(payload.substring(_payloadPrefix.length)) as Map<String, dynamic>;
      onOpen(PushMessage.fromData(data: data));
    });

    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_showWhileOpen))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen((m) => onOpen(_toMessage(m))))
      // ignore: deprecated_member_use, classic token (see the class comment)
      ..add(_fcm.onTokenRefresh.listen(onToken));

    // ignore: deprecated_member_use, classic token (see the class comment)
    final token = await _fcm.getToken();
    if (token != null) onToken(token);

    // The notification that started the app from closed.
    final initial = await _fcm.getInitialMessage();
    if (initial != null) onOpen(_toMessage(initial));
  }

  /// Shows a message that arrived while the app is open.
  Future<void> _showWhileOpen(RemoteMessage message) async {
    final push = _toMessage(message);
    if (push.title.isEmpty && push.body.isEmpty) return;
    await LocalNotifications.plugin.show(
      id: _nextId++,
      title: push.title,
      body: push.body,
      payload: '$_payloadPrefix${jsonEncode(message.data)}',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(push.body),
        ),
      ),
    );
  }

  static PushMessage _toMessage(RemoteMessage message) => PushMessage.fromData(
    title: message.notification?.title,
    body: message.notification?.body,
    data: message.data,
  );

  @override
  Future<void> stop() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    // ignore: deprecated_member_use, classic token (see the class comment)
    await _fcm.deleteToken();
  }
}
