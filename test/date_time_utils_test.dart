import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cApplied', () {
    test('combines the date with the given time', () {
      final date = DateTime(2023, 9, 13, 8, 15, 30, 500);
      final result = date.cApplied(const TimeOfDay(hour: 15, minute: 30));

      expect(result, DateTime(2023, 9, 13, 15, 30));
      expect(result.hour, 15);
      expect(result.minute, 30);
      expect(result.second, 0);
      expect(result.millisecond, 0);
    });
  });

  group('DateTime.cGetFormattedDate', () {
    final date = DateTime(2023, 9, 13);

    test('uses dd/MM/yyyy by default', () {
      expect(date.cGetFormattedDate(), '13/09/2023');
    });

    test('uses a custom format', () {
      expect(date.cGetFormattedDate(format: 'MM-dd-yyyy'), '09-13-2023');
      expect(date.cGetFormattedDate(format: 'yyyy/MM/dd'), '2023/09/13');
    });
  });

  group('String.cGetFormattedDate', () {
    test('parses and formats an ISO date string', () {
      expect('2023-09-13'.cGetFormattedDate(), '13/09/2023');
      expect(
        '2023-09-13'.cGetFormattedDate(format: 'MMMM d, y'),
        'September 13, 2023',
      );
    });

    test('returns the original string when parsing fails', () {
      expect('not a date'.cGetFormattedDate(), 'not a date');
    });
  });

  group('cGetDateFromString', () {
    test('parses valid date strings', () {
      expect(
        '2023-09-26 14:30:00'.cGetDateFromString(),
        DateTime(2023, 9, 26, 14, 30),
      );
    });

    test('returns null for invalid date strings', () {
      expect('not a date'.cGetDateFromString(), isNull);
    });
  });

  group('cDateToAging', () {
    test('describes just-now dates', () {
      final date = DateTime.now().subtract(const Duration(seconds: 5));

      expect(date.cDateToAging(), 'Just now');
    });

    test('describes minutes, hours, and days', () {
      final now = DateTime.now();

      expect(
        now.subtract(const Duration(minutes: 5)).cDateToAging(),
        '5 minutes ago',
      );
      expect(
        now.subtract(const Duration(hours: 3)).cDateToAging(),
        '3 hours ago',
      );
      expect(
        now.subtract(const Duration(days: 2)).cDateToAging(),
        '2 days ago',
      );
    });

    test('describes months and years', () {
      final now = DateTime.now();

      expect(
        now.subtract(const Duration(days: 70)).cDateToAging(),
        '2 months ago',
      );
      expect(
        now.subtract(const Duration(days: 400)).cDateToAging(),
        '1 year ago',
      );
    });

    test('treats exact 30-day and 365-day boundaries correctly', () {
      final now = DateTime.now();

      expect(
        now.subtract(const Duration(days: 30)).cDateToAging(),
        '1 month ago',
      );
      expect(
        now.subtract(const Duration(days: 365)).cDateToAging(),
        '1 year ago',
      );
    });

    test('describes future dates with an In prefix', () {
      final now = DateTime.now();

      expect(
        now.add(const Duration(hours: 3, minutes: 30)).cDateToAging(),
        'In 3 hours',
      );
      expect(
        now.add(const Duration(days: 5, hours: 1)).cDateToAging(),
        'In 5 days',
      );
      expect(
        now.add(const Duration(days: 400)).cDateToAging(),
        'In 1 year',
      );
    });

    test('works on date strings', () {
      final date = DateTime.now().subtract(const Duration(days: 3));

      expect(date.toIso8601String().cDateToAging(), '3 days ago');
    });

    test('returns the original string when parsing fails', () {
      expect('not a date'.cDateToAging(), 'not a date');
    });
  });
}
