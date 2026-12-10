import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/notifications/local_notifications.dart';
import 'package:getlead_hq/features/reminders/domain/report_reminder_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The reminder as a phone notification (flutter_local_notifications).
///
/// Scheduled as an exact alarm when Android allows it (by default up to
/// Android 13), so it shows at the chosen minute. Otherwise it falls back to
/// "inexact", which some phones (e.g. Honor) deliver several minutes late.
/// Android 13+ asks the user once for notification permission, the first
/// time a reminder is set.
class LocalReportReminderScheduler implements ReportReminderScheduler {
  static const int _id = 1001;
  static const String _payload = 'daily_report';

  final FlutterLocalNotificationsPlugin _plugin;

  /// Called when the user taps the reminder while the app is running.
  final VoidCallback onTap;

  bool _ready = false;
  bool _askedPermission = false;

  LocalReportReminderScheduler({required this.onTap, FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? LocalNotifications.plugin;

  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await LocalNotifications.ensureInitialized();
    LocalNotifications.onTap(_payload, (_) => onTap());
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
  Future<void> schedule(DateTime at, {required bool beforeCutoff}) async {
    // Mention the 6:30 PM cutoff only while it is still ahead.
    final body = beforeCutoff ? AppStrings.reportReminderBody : AppStrings.reportReminderBodyShort;
    await _init();
    await _askPermissionOnce();
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    await _plugin.zonedSchedule(
      id: _id,
      // The same moment in time; the zone only labels it.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      title: AppStrings.reportReminderTitle,
      body: body,
      payload: _payload,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_report_reminder',
          AppStrings.reportReminderChannel,
          channelDescription: AppStrings.reportReminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          // Shows both lines when the notification is expanded.
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(),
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
