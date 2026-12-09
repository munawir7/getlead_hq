/// The server's timezone: Asia/Kolkata (IST, UTC+5:30, no daylight saving).
const Duration serverUtcOffset = Duration(hours: 5, minutes: 30);

/// Reads a date-time from the API and returns it in the phone's time.
///
/// - Without a zone ("2026-11-30 13:12:00") the value is server time,
///   Asia/Kolkata, so 13:12 means 13:12 IST on any phone, whatever
///   timezone the phone is set to.
/// - With a zone ("...Z", "+05:30") the value is used as sent.
DateTime? parseApiDateTime(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  if (value.isEmpty) return null;

  final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false).hasMatch(value);
  if (hasZone || !value.contains(':')) return DateTime.tryParse(value)?.toLocal();

  // Read the wall-clock numbers as-is, then shift IST to UTC.
  final wallClock = DateTime.tryParse('${value}Z');
  return wallClock?.subtract(serverUtcOffset).toLocal();
}

/// "3d ago", "5h ago", "12m ago", "just now".
String timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  // A clock a little ahead on the server must not show a negative time.
  if (diff.isNegative) return 'just now';
  if (diff.inDays > 0) return '${diff.inDays}d ago';
  if (diff.inHours > 0) return '${diff.inHours}h ago';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
  return 'just now';
}
