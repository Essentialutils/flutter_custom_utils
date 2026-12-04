import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

String _normalize(String value) =>
    value.replaceAll('\u202F', ' ').replaceAll('\u00A0', ' ');

void main() {
  setUp(() {
    Intl.defaultLocale = 'en_US';
  });

  tearDown(() {
    Intl.defaultLocale = null;
  });

  group('cTimeOfDayToString', () {
    test('formats a time in 12-hour AM/PM form', () {
      expect(
        _normalize(const TimeOfDay(hour: 14, minute: 30).cTimeOfDayToString()),
        '2:30 PM',
      );
      expect(
        _normalize(const TimeOfDay(hour: 0, minute: 5).cTimeOfDayToString()),
        '12:05 AM',
      );
    });

    test('returns Invalid date for null', () {
      const TimeOfDay? time = null;

      expect(time.cTimeOfDayToString(), 'Invalid date');
    });
  });

  group('cToTimeOfDay', () {
    test('parses 12-hour strings', () {
      expect('2:30 PM'.cToTimeOfDay(), const TimeOfDay(hour: 14, minute: 30));
      expect('2:30 pm'.cToTimeOfDay(), const TimeOfDay(hour: 14, minute: 30));
      expect('12:00 AM'.cToTimeOfDay(), const TimeOfDay(hour: 0, minute: 0));
      expect('12:00 PM'.cToTimeOfDay(), const TimeOfDay(hour: 12, minute: 0));
    });

    test('parses 24-hour strings', () {
      expect('14:30'.cToTimeOfDay(), const TimeOfDay(hour: 14, minute: 30));
      expect('00:05'.cToTimeOfDay(), const TimeOfDay(hour: 0, minute: 5));
    });

    test('returns null for invalid strings', () {
      expect('not a time'.cToTimeOfDay(), isNull);
      expect(''.cToTimeOfDay(), isNull);
    });
  });
}
