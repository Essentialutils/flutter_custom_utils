import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cFirst', () {
    test('returns null for an empty iterable', () {
      expect(<int>[].cFirst, isNull);
      expect(<String>{}.cFirst, isNull);
    });

    test('returns the first item', () {
      expect([1, 2, 3].cFirst, 1);
      expect(['a', 'b'].cFirst, 'a');
    });
  });

  group('cFirstWhere', () {
    test('returns the first matching item', () {
      expect([1, 2, 3, 4].cFirstWhere((value) => value.isEven), 2);
    });

    test('returns null when nothing matches', () {
      expect([1, 3, 5].cFirstWhere((value) => value.isEven), isNull);
    });

    test('returns null for an empty iterable', () {
      expect(<int>[].cFirstWhere((value) => true), isNull);
    });
  });

  group('cRandomSelect', () {
    test('returns null for an empty list', () {
      expect(<int>[].cRandomSelect, isNull);
    });

    test('returns the only item of a single-element list', () {
      expect(['only'].cRandomSelect, 'only');
    });

    test('always returns an item contained in the list', () {
      final list = [1, 2, 3, 4, 5];

      for (var i = 0; i < 50; i++) {
        expect(list.cRandomSelect, isIn(list));
      }
    });

    test('can return different items over many calls', () {
      final list = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
      final results = <int?>{};

      for (var i = 0; i < 200; i++) {
        results.add(list.cRandomSelect);
      }

      expect(results.length, greaterThan(1));
    });
  });
}
