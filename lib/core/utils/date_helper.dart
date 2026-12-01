import 'package:intl/intl.dart';

final DateFormat _apiDate = DateFormat('yyyy-MM-dd');
final DateFormat _displayDate = DateFormat('EEE, d MMM yyyy');
final DateFormat _shortDate = DateFormat('EEE, d MMM');
final DateFormat _time = DateFormat('hh:mm a');
final DateFormat _mediumDate = DateFormat('dd MMM yyyy');
final DateFormat _longDate = DateFormat('dd MMMM yyyy');

final DateFormat _fullDate = DateFormat('EEEE, d MMMM yyyy');
final DateFormat _monthYear = DateFormat('MMMM yyyy');

/// Saturday, 28 November 2026
String formatFullDate(DateTime date) => _fullDate.format(date);

/// November 2026
String formatMonthYear(DateTime date) => _monthYear.format(date);

/// 05:54 PM
String formatClock(DateTime time) => _time.format(time);

/// "8h 30m", "8h", "0h"
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
}

/// Time between two dates like the web: "1y 2m", "5m 1d", "12d", "0d".
String formatElapsed(DateTime from, DateTime to) {
  var years = to.year - from.year;
  var months = to.month - from.month;
  var days = to.day - from.day;
  if (days < 0) {
    months--;
    days += DateTime(to.year, to.month, 0).day; // days in the previous month
  }
  if (months < 0) {
    years--;
    months += 12;
  }
  if (years < 0) return '0d';

  final parts = [
    if (years > 0) '${years}y',
    if (months > 0) '${months}m',
    if (years == 0 && days > 0) '${days}d',
  ];
  return parts.isEmpty ? '0d' : parts.join(' ');
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

final DateFormat _compactDate = DateFormat('d MMM yyyy');

/// 1 Oct 2026 (task cards, like the web board)
String formatCompactDate(DateTime date) => _compactDate.format(date);

/// 01 Oct 2026
String formatMediumDate(DateTime date) => _mediumDate.format(date);

/// 14 October 2003
String formatLongDate(DateTime date) => _longDate.format(date);

const List<String> _timePatterns = ['HH:mm:ss', 'HH:mm'];

/// 2026-11-25 (format the API expects).
String toApiDate(DateTime date) => _apiDate.format(date);

/// Wed, 25 Nov 2026
String formatDisplayDate(DateTime date) => _displayDate.format(date);

/// Wed, 25 Nov
String formatShortDate(DateTime date) => _shortDate.format(date);

/// "5:30 PM", "05:30 pm", "5: 30PM" (spaces and case are tidied).
final RegExp _twelveHour = RegExp(r'^(\d{1,2})\s*:\s*(\d{2})\s*([AaPp])\.?\s*[Mm]\.?$');

/// The report summary sends a normal 12-hour time ("5:30 PM"), which is
/// shown as sent, only tidied ("5: 30pm" → "5:30 PM").
/// Other shapes ("17:54:00", "2026-11-24 17:54:00", ISO) are converted
/// to "05:54 PM". Falls back to the raw value so nothing is ever hidden.
String formatReportTime(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return '';

  final twelve = _twelveHour.firstMatch(value);
  if (twelve != null) {
    final hour = int.parse(twelve[1]!);
    final minute = int.parse(twelve[2]!);
    if (hour >= 1 && hour <= 12 && minute < 60) {
      return '${twelve[1]}:${twelve[2]} ${twelve[3]!.toUpperCase()}M';
    }
    return value;
  }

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
