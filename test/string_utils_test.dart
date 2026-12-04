import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cFormUrlEncode', () {
    test('returns an empty string for an empty map', () {
      expect(cFormUrlEncode({}), isEmpty);
    });

    test('encodes a single key and value', () {
      expect(
        cFormUrlEncode({'name': 'Jane Doe'}),
        'name=Jane+Doe',
      );
    });

    test('encodes reserved characters', () {
      expect(
        cFormUrlEncode({'a b': 'c&d', 'x': 'y=z'}),
        'a+b=c%26d&x=y%3Dz',
      );
    });

    test('encodes unicode values as UTF-8', () {
      expect(cFormUrlEncode({'name': 'café'}), 'name=caf%C3%A9');
    });

    test('joins multiple entries with &', () {
      expect(
        cFormUrlEncode({'a': '1', 'b': '2', 'c': '3'}),
        'a=1&b=2&c=3',
      );
    });

    test('round-trips through Uri.splitQueryString', () {
      final data = {'a b': 'c&d', 'symbols': '~!@#\$%^&*()', 'x': 'y=z'};
      final encoded = cFormUrlEncode(data);

      expect(Uri.splitQueryString(encoded), data);
    });
  });

  group('cToBoolean', () {
    test('parses true values', () {
      for (final value in ['true', 'TRUE', 'True', '1', ' 1 ']) {
        expect(value.cToBoolean, isTrue, reason: value);
      }
    });

    test('parses false values', () {
      for (final value in ['false', 'FALSE', 'False', '0', ' 0 ']) {
        expect(value.cToBoolean, isFalse, reason: value);
      }
    });

    test('throws FormatException for invalid values', () {
      expect(() => 'maybe'.cToBoolean, throwsFormatException);
      expect(() => ''.cToBoolean, throwsFormatException);
    });
  });

  group('cIsDigit / cIsNumeric', () {
    test('cIsDigit accepts only digits', () {
      expect('123'.cIsDigit, isTrue);
      expect('0'.cIsDigit, isTrue);
      expect('12.5'.cIsDigit, isFalse);
      expect('-12'.cIsDigit, isFalse);
      expect('+12'.cIsDigit, isFalse);
      expect(' 12'.cIsDigit, isFalse);
      expect(''.cIsDigit, isFalse);
    });

    test('cIsNumeric accepts integers and doubles', () {
      expect('123'.cIsNumeric, isTrue);
      expect('12.5'.cIsNumeric, isTrue);
      expect('-12'.cIsNumeric, isTrue);
      expect('1e3'.cIsNumeric, isTrue);
      expect('abc'.cIsNumeric, isFalse);
      expect(''.cIsNumeric, isFalse);
      expect('NaN'.cIsNumeric, isFalse);
      expect('Infinity'.cIsNumeric, isFalse);
    });
  });

  group('cIsPhoneIND', () {
    test('accepts valid 10-digit numbers starting with 6-9', () {
      for (final value in [
        '6000000000',
        '7000000000',
        '8999999999',
        '9876543210',
      ]) {
        expect(value.cIsPhoneIND, isTrue, reason: value);
      }
    });

    test('rejects invalid numbers', () {
      for (final value in [
        '1234567890',
        '5876543210',
        '98765',
        '98765432101',
        '98765.43210',
        '+919876543210',
        '',
      ]) {
        expect(value.cIsPhoneIND, isFalse, reason: value);
      }
    });
  });
}
