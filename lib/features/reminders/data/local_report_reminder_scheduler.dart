import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/features/reminders/domain/report_reminder_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The reminder as a phone notification (flutter_local_notifications).
///
/// Scheduled "inexact" (Android may deliver it a few minutes late), so no
/// exact-alarm permission is needed. Android 13+ asks the user once for
/// notification permission, the first time a reminder is set.
class LocalReportReminderScheduler implements ReportReminderScheduler {
  static const int _id = 1001;
  static const String _payload = 'daily_report';

  final FlutterLocalNotificationsPlugin _plugin;

  /// Called when the user taps the reminder while the app is running.
  final VoidCallback onTap;

  bool _ready = false;
  bool _askedPermission = false;

  LocalReportReminderScheduler({required this.onTap, FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked when the first reminder is set, not at start.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == _payload) onTap();
      },
    );
    _ready = true;
  }

  Future<void> _askPermissionOnce() async {
    if (_askedPermission) return;
    _askedPermission = true;
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> schedule(DateTime at) async {
    await _init();
    await _askPermissionOnce();
    await _plugin.zonedSchedule(
      id: _id,
      // The same moment in time; the zone only labels it.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      title: AppStrings.reportReminderTitle,
      body: AppStrings.reportReminderBody,
      payload: _payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_report_reminder',
          AppStrings.reportReminderChannel,
          channelDescription: AppStrings.reportReminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          // Shows both lines when the notification is expanded.
          styleInformation: BigTextStyleInformation(AppStrings.reportReminderBody),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }

  @override
  Future<bool> wasLaunchedByReminder() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false) &&
        details?.notificationResponse?.payload == _payload;
  }
}
