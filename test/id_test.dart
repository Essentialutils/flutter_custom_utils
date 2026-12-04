import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ID', () {
    test('rejects machine ids outside the supported range', () {
      expect(() => ID(-1), throwsArgumentError);
      expect(() => ID(ID.MAX_MACHINE_ID + 1), throwsArgumentError);
      expect(ID(0).machineId, 0);
      expect(ID(ID.MAX_MACHINE_ID).machineId, ID.MAX_MACHINE_ID);
    });

    group('getUniqueID', () {
      test('returns random characters instead of one repeated character', () {
        final generator = ID(1);
        final values = List.generate(
          100,
          (_) => generator.getUniqueID(8, false),
        );

        expect(values.toSet(), hasLength(values.length));
        for (final value in values) {
          expect(value, hasLength(8));
          expect(RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value), isTrue);
          expect(value.split('').toSet().length, greaterThan(1));
        }
      });

      test('respects the requested length and timestamp flag', () {
        final generator = ID(0);

        expect(generator.getUniqueID(0, false), isEmpty);
        expect(generator.getUniqueID(4, false), hasLength(4));
        expect(generator.getUniqueID(4).length, greaterThan(4));
      });

      test('rejects a negative length', () {
        expect(() => ID(0).getUniqueID(-1), throwsArgumentError);
      });
    });

    group('snowflake', () {
      test('generates unique synchronous ids', () {
        final generator = ID(3);
        final ids = List.generate(100, (_) => generator.getSnowflakeID());

        expect(ids.toSet(), hasLength(ids.length));
      });

      test('generates unique async ids across sequence overflow', () async {
        final generator = ID(3);
        final ids = <String>[];

        // More than one millisecond's worth of IDs forces the async path to
        // wait for the next millisecond at least once.
        for (var i = 0; i < ID.MAX_SEQUENCE + 20; i++) {
          ids.add(await generator.getSnowflakeIDAsync());
        }

        expect(ids.toSet(), hasLength(ids.length));
      });
    });
  });
}
