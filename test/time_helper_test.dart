import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/utils/time_helper.dart';

void main() {
  group('parseApiDateTime (server time is Asia/Kolkata)', () {
    // 13:12 IST = 07:42 UTC.
    final utc = DateTime.utc(2026, 11, 30, 7, 42);

    test('a time without a zone is IST: 13:12 stays 13:12 IST', () {
      expect(parseApiDateTime('2026-11-30 13:12:00')!.toUtc(), utc);
      expect(parseApiDateTime('2026-11-30T13:12:00')!.toUtc(), utc);
      expect(parseApiDateTime('2026-11-30 13:12:00.000000')!.toUtc(), utc);
    });

    test('a time with a zone is used as sent', () {
      expect(parseApiDateTime('2026-11-30T07:42:00.000000Z')!.toUtc(), utc);
      expect(parseApiDateTime('2026-11-30T13:12:00+05:30')!.toUtc(), utc);
    });

    test('the result is in phone time', () {
      expect(parseApiDateTime('2026-11-30 13:12:00')!.isUtc, isFalse);
    });

    test('empty or broken values give null', () {
      expect(parseApiDateTime(null), isNull);
      expect(parseApiDateTime(''), isNull);
      expect(parseApiDateTime('yesterday'), isNull);
    });
  });

  group('timeAgo', () {
    test('a change made just now (IST from the server) shows "just now"', () {
      final nowIst = DateTime.now().toUtc().add(serverUtcOffset);
      final raw = nowIst.toIso8601String().replaceFirst('T', ' ').split('.').first;
      expect(timeAgo(parseApiDateTime(raw)!), 'just now');
    });

    test('2 hours ago IST shows 2h ago', () {
      final istTwoHoursAgo = DateTime.now()
          .toUtc()
          .add(serverUtcOffset)
          .subtract(const Duration(hours: 2, minutes: 1));
      final raw = istTwoHoursAgo.toIso8601String().replaceFirst('T', ' ').split('.').first;
      expect(timeAgo(parseApiDateTime(raw)!), '2h ago');
    });

    test('never shows a negative time', () {
      expect(timeAgo(DateTime.now().add(const Duration(minutes: 2))), 'just now');
    });
  });
}
