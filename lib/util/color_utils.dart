import 'package:flutter/widgets.dart';

/// Extension on the `Color` class to convert a Color object to its
/// hexadecimal representation.
extension ColorExtension on Color {
  /// Converts the color to a hexadecimal string.
  ///
  /// By default the result is a six-digit `#rrggbb` string. Pass [withAlpha] to
  /// include the alpha channel (`#aarrggbb`) and [leadingHashSign] to control
  /// the `#` prefix.
  ///
  /// ```dart
  /// const color = Color(0xFF42A5F5);
  /// color.cToHex();                        // '#42a5f5'
  /// color.cToHex(withAlpha: true);         // '#ff42a5f5'
  /// color.cToHex(leadingHashSign: false);  // '42a5f5'
  /// ```
  String cToHex({
    bool leadingHashSign = true,
    bool withAlpha = false,
  }) {
    // ignore: deprecated_member_use
    final argb = value;
    final buffer = StringBuffer();
    if (leadingHashSign) {
      buffer.write('#');
    }
    if (withAlpha) {
      buffer.write(_byteToHex((argb >> 24) & 0xFF));
    }
    buffer
      ..write(_byteToHex((argb >> 16) & 0xFF))
      ..write(_byteToHex((argb >> 8) & 0xFF))
      ..write(_byteToHex(argb & 0xFF));
    return buffer.toString();
  }
}

String _byteToHex(int byte) => byte.toRadixString(16).padLeft(2, '0');

/// Extension on the `String` class to convert a hexadecimal color
/// representation to a Color object.
extension ColorCodeExtension on String {
  /// Converts a hexadecimal color string to a [Color].
  ///
  /// Accepts `#rgb`, `#argb`, `#rrggbb`, and `#aarrggbb`, with or without the
  /// leading `#` (a `0x` prefix is also accepted). The shorthand forms are
  /// expanded, and six-digit values are treated as fully opaque.
  ///
  /// Throws a [FormatException] when the input is not a valid hex color.
  ///
  /// ```dart
  /// '#42A5F5'.cToColor();    // Color(0xFF42A5F5)
  /// '#FF42A5F5'.cToColor();  // Color(0xFF42A5F5)
  /// '#abc'.cToColor();       // Color(0xFFAABBCC)
  /// ```
  Color cToColor() {
    var hex = trim();
    if (hex.startsWith('#')) {
      hex = hex.substring(1);
    } else if (hex.toLowerCase().startsWith('0x')) {
      hex = hex.substring(2);
    }

    if (hex.length == 3 || hex.length == 4) {
      hex = hex.split('').map((char) => '$char$char').join();
    }
    if (hex.length == 6) {
      hex = 'ff$hex';
    }
    if (hex.length != 8) {
      throw FormatException('Invalid hex color: $this');
    }

    final value = int.tryParse(hex, radix: 16);
    if (value == null) {
      throw FormatException('Invalid hex color: $this');
    }
    return Color(value);
  }
}
