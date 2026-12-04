import 'dart:developer';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

import 'package:flutter_custom_utils/util/color_utils.dart';

///
/// Logs data in green color in Visual Studio Code (VS Code) console.
///
/// Usage:
/// ```dart
/// cLog("This is a green log message");
/// ```
///
void cLog(
  String body, {
  String n = 'repad.dev',
}) {
  log('\x1B[32m $body \x1B[0m', name: n);
}

/// Returns a URL for a placeholder image with the specified dimensions and colors.
///
/// @param w The width of the placeholder image.
/// @param h The height of the placeholder image.
/// @param backgroundColor The background color of the placeholder image in hex format. Defaults to grey.
/// @param textColor The text color of the placeholder image in hex format. Defaults to white.
///
/// @return A URL for the placeholder image.
///
/// Example usage:
///
/// ```dart
/// String url = getPlaceHolderImage(w: 200, h: 100, backgroundColor: "FF0000", textColor: "00FF00");
/// print(url); // Output: https://placehold.co/200x100/FF0000/00FF00.webp
/// ```
String getPlaceHolderImage({
  required double w,
  required double h,
  String? backgroundColor,
  String textColor = 'FFFFFF',
}) {
  final background =
      (backgroundColor ?? Colors.grey.cToHex(leadingHashSign: false))
          .replaceAll('#', '');
  final foreground = textColor.replaceAll('#', '');
  return 'https://placehold.co/${w.round()}x${h.round()}/'
      '$background/$foreground.webp';
}

///
/// Takes a screenshot of a widget using a [GlobalKey] and returns it as a
/// [Uint8List] (PNG image).
///
/// The key must be attached to a [RepaintBoundary] that has been painted at
/// least once. Wrap the widget you want to capture in a [RepaintBoundary] and
/// pass that key here.
///
/// Use [pixelRatio] to control the resolution of the captured image. A higher
/// value produces a sharper but larger image.
///
/// Usage:
/// ```dart
/// final GlobalKey key = GlobalKey();
/// // ...
/// RepaintBoundary(
///   key: key,
///   child: const Text('Capture me'),
/// );
/// // ...
/// final Uint8List screenshot = await cTakePicture(key);
/// ```
///
/// Throws a [StateError] when the key is not attached to a widget, and an
/// [ArgumentError] when it is attached to a widget other than a
/// [RepaintBoundary].
///
Future<Uint8List> cTakePicture(
  GlobalKey key, {
  double pixelRatio = 3.0,
}) async {
  if (pixelRatio <= 0) {
    throw ArgumentError.value(
      pixelRatio,
      'pixelRatio',
      'Must be greater than zero.',
    );
  }

  final context = key.currentContext;
  if (context == null) {
    throw StateError('The GlobalKey is not attached to a widget.');
  }

  final renderObject = context.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw ArgumentError(
      'The GlobalKey must be attached to a RepaintBoundary. '
      'Wrap the widget you want to capture in a RepaintBoundary.',
    );
  }

  final image = await renderObject.toImage(pixelRatio: pixelRatio);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode the screenshot as a PNG image.');
    }
    return byteData.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
