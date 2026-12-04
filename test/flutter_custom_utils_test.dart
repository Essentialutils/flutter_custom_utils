import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the barrel export exposes the public utilities', () {
    expect('123'.cIsDigit, isTrue);
    expect('true'.cToBoolean, isTrue);
    expect(cFormUrlEncode({'a': 'b'}), 'a=b');
    expect(1.cSeconds, const Duration(seconds: 1));
    expect([1, 2].cFirst, 1);
  });
}
