import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';
import 'package:getlead_hq/features/reminders/domain/reminder_settings_repository.dart';

/// Keeps the reminder time in the phone's secure storage ("17:30").
/// A phone setting: it stays after logout.
class SecureReminderSettingsRepository implements ReminderSettingsRepository {
  static const String _key = 'report_reminder_time';

  final FlutterSecureStorage _storage;

  SecureReminderSettingsRepository(this._storage);

  @override
  Future<ReminderTime> readTime() async {
    try {
      return ReminderTime.fromStorage(await _storage.read(key: _key));
    } catch (_) {
      // Unreadable storage: fall back to the default time.
      return ReminderTime.defaultTime;
    }
  }

  @override
  Future<void> saveTime(ReminderTime time) => _storage.write(key: _key, value: time.toStorage());
}
