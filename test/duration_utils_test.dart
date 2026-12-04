import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('duration conversion', () {
    test('cMilliseconds converts to milliseconds', () {
      expect(500.cMilliseconds, const Duration(milliseconds: 500));
      expect(1.5.cMilliseconds, const Duration(microseconds: 1500));
    });

    test('cSeconds converts to seconds', () {
      expect(5.cSeconds, const Duration(seconds: 5));
      expect(0.5.cSeconds, const Duration(milliseconds: 500));
    });

    test('cMinutes converts to minutes', () {
      expect(2.cMinutes, const Duration(minutes: 2));
      expect(1.5.cMinutes, const Duration(minutes: 1, seconds: 30));
    });

    test('cHours converts to hours', () {
      expect(2.cHours, const Duration(hours: 2));
      expect(1.5.cHours, const Duration(hours: 1, minutes: 30));
    });

    test('cDays converts to days', () {
      expect(3.cDays, const Duration(days: 3));
      expect(0.5.cDays, const Duration(hours: 12));
    });
  });

  group('cDelay', () {
    test('invokes the callback after the duration', () async {
      var called = false;
      await Duration.zero.cDelay(() {
        called = true;
      });

      expect(called, isTrue);
    });

    test('returns the callback result', () async {
      var called = false;
      await const Duration(milliseconds: 1).cDelay(() {
        called = true;
        return 42;
      });

      expect(called, isTrue);
    });

    test('works on num values and returns the callback result', () async {
      var called = false;
      await 0.cDelay(() {
        called = true;
        return 'done';
      });

      expect(called, isTrue);
    });
  });
}
