import 'package:flutter/foundation.dart';

/// Safe readers for API replies. Field types sometimes vary (an id as 17 or
/// "17", a missing name), and one odd row must not hide a whole list.

/// A whole number from a number or numeric text; null when it is not one.
int? jsonInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString().trim() ?? '');
}

/// Text, or '' when missing.
String jsonText(Object? value) => value?.toString() ?? '';

/// Parses every row of [list] with [parse]. A row that is not an object or
/// fails to parse is skipped (only its error type is logged, in debug
/// builds; never the row, which holds user data). Not a list → empty.
List<T> parseRows<T>(Object? list, T Function(Map<String, dynamic> row) parse) {
  if (list is! List) return [];
  final rows = <T>[];
  for (final item in list) {
    if (item is! Map) continue;
    try {
      rows.add(parse(Map<String, dynamic>.from(item)));
    } catch (e) {
      if (kDebugMode) debugPrint('Skipped a row that could not be read: ${e.runtimeType}');
    }
  }
  return rows;
}
