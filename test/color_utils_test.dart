import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cToHex', () {
    const color = Color(0xFF42A5F5);

    test('returns six-digit lowercase hex by default', () {
      expect(color.cToHex(), '#42a5f5');
    });

    test('includes alpha when requested', () {
      expect(color.cToHex(withAlpha: true), '#ff42a5f5');
      expect(const Color(0x8042A5F5).cToHex(withAlpha: true), '#8042a5f5');
    });

    test('can omit the leading hash sign', () {
      expect(color.cToHex(leadingHashSign: false), '42a5f5');
      expect(
        color.cToHex(withAlpha: true, leadingHashSign: false),
        'ff42a5f5',
      );
    });
  });

  group('cToColor', () {
    test('parses #rrggbb', () {
      expect('#42A5F5'.cToColor(), const Color(0xFF42A5F5));
    });

    test('parses #aarrggbb', () {
      expect('#FF42A5F5'.cToColor(), const Color(0xFF42A5F5));
      expect('#8042A5F5'.cToColor(), const Color(0x8042A5F5));
    });

    test('parses values without a hash sign', () {
      expect('42A5F5'.cToColor(), const Color(0xFF42A5F5));
      expect('FF42A5F5'.cToColor(), const Color(0xFF42A5F5));
    });

    test('parses a 0x prefix', () {
      expect('0xFF42A5F5'.cToColor(), const Color(0xFF42A5F5));
    });

    test('expands #rgb and #argb shorthand', () {
      expect('#abc'.cToColor(), const Color(0xFFAABBCC));
      expect('#8abc'.cToColor(), const Color(0x88AABBCC));
    });

    test('round-trips opaque colors', () {
      const color = Color(0xFF42A5F5);
      expect(color.cToHex().cToColor(), color);
    });

    test('round-trips colors with alpha', () {
      const color = Color(0x8042A5F5);
      expect(color.cToHex(withAlpha: true).cToColor(), color);
    });

    test('throws FormatException for invalid input', () {
      for (final value in [
        '',
        '#12',
        '#12345',
        '#1234567',
        '#GGGGGG',
        'nope',
      ]) {
        expect(() => value.cToColor(), throwsFormatException, reason: value);
      }
    });
  });

  group('getPlaceHolderImage', () {
    test('rounds dimensions and builds the expected URL', () {
      expect(
        getPlaceHolderImage(
          w: 200,
          h: 100,
          backgroundColor: 'FF0000',
          textColor: '00FF00',
        ),
        'https://placehold.co/200x100/FF0000/00FF00.webp',
      );
    });

    test('uses grey when no background is provided', () {
      expect(
        getPlaceHolderImage(w: 200.4, h: 100.6),
        'https://placehold.co/200x101/9e9e9e/FFFFFF.webp',
      );
    });

    test('strips hash signs from colors', () {
      expect(
        getPlaceHolderImage(
          w: 10,
          h: 10,
          backgroundColor: '#FF0000',
          textColor: '#00FF00',
        ),
        'https://placehold.co/10x10/FF0000/00FF00.webp',
      );
    });
  });
}
