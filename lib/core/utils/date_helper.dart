import 'package:intl/intl.dart';

final DateFormat _apiDate = DateFormat('yyyy-MM-dd');
final DateFormat _displayDate = DateFormat('EEE, d MMM yyyy');
final DateFormat _shortDate = DateFormat('EEE, d MMM');
final DateFormat _time = DateFormat('hh:mm a');

const List<String> _timePatterns = ['HH:mm:ss', 'HH:mm', 'hh:mm a', 'h:mm a'];

/// 2026-11-25 (format the API expects).
String toApiDate(DateTime date) => _apiDate.format(date);

/// Wed, 25 Nov 2026
String formatDisplayDate(DateTime date) => _displayDate.format(date);

/// Wed, 25 Nov
String formatShortDate(DateTime date) => _shortDate.format(date);

/// Turns any time the API sends ("17:54:00", "2026-11-24 17:54:00",
/// ISO with timezone, "05:54 PM") into "05:54 PM".
/// Falls back to the raw value so nothing is ever hidden.
String formatReportTime(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return '';

  final full = DateTime.tryParse(value);
  if (full != null) return _time.format(full.toLocal());

  for (final pattern in _timePatterns) {
    try {
      return _time.format(DateFormat(pattern).parseStrict(value));
    } catch (_) {
      // Try the next pattern.
    }
  }
  return value;
}
