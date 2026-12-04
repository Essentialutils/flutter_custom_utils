import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cToDistance', () {
    test('formats values below one kilometre as metres', () {
      expect(0.0.cToDistance, '0 m');
      expect(5.75.cToDistance, '5.75 m');
      expect(999.0.cToDistance, '999 m');
    });

    test('formats values at or above one kilometre as kilometres', () {
      expect(1000.0.cToDistance, '1 km');
      expect(1500.0.cToDistance, '1.50 km');
      expect(2340.0.cToDistance, '2.34 km');
    });
  });

  group('cToWeight', () {
    test('formats values below one kilogram as grams', () {
      expect(500.0.cToWeight, '500.0 g');
      expect(999.0.cToWeight, '999.0 g');
    });

    test('formats values at or above one kilogram as kilograms', () {
      expect(1000.0.cToWeight, '1.0 kg');
      expect(1500.0.cToWeight, '1.5 kg');
      expect(1250.0.cToWeight, '1.25 kg');
    });
  });

  group('cGetOffer', () {
    test('calculates the discount percentage', () {
      expect(
        cGetOffer(offerPrice: 45, ordinalPrice: 60),
        '25 %',
      );
      expect(
        cGetOffer(offerPrice: 20, ordinalPrice: 60),
        '66.67 %',
      );
      expect(
        cGetOffer(offerPrice: 0, ordinalPrice: 100),
        '100 %',
      );
    });

    test('rounds when requested', () {
      expect(
        cGetOffer(offerPrice: 20, ordinalPrice: 60, round: true),
        '67 %',
      );
      expect(
        cGetOffer(offerPrice: 45, ordinalPrice: 60, round: true),
        '25 %',
      );
    });

    test('applies a prefix and suffix', () {
      expect(
        cGetOffer(
          offerPrice: 45,
          ordinalPrice: 60,
          prefix: 'Save ',
          suffix: ' off',
        ),
        'Save 25 off',
      );
    });

    test('supports negative discounts when the offer exceeds the price', () {
      expect(
        cGetOffer(offerPrice: 80, ordinalPrice: 60),
        '-33.33 %',
      );
    });
  });
}
