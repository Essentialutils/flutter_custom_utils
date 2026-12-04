import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpBoundary(WidgetTester tester, GlobalKey key) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: const SizedBox(
            width: 10,
            height: 10,
            child: ColoredBox(color: Color(0xFFFF0000)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('cTakePicture', () {
    testWidgets('captures a RepaintBoundary as a PNG', (tester) async {
      final key = GlobalKey();
      await _pumpBoundary(tester, key);

      final bytes = await tester.runAsync(() => cTakePicture(key));

      expect(bytes, isNotNull);
      expect(bytes, isNotEmpty);
      expect(
        bytes!.take(8).toList(),
        [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
      );
    });

    testWidgets('honors the pixel ratio', (tester) async {
      final key = GlobalKey();
      await _pumpBoundary(tester, key);

      final bytes = await tester.runAsync(
        () => cTakePicture(key, pixelRatio: 2),
      );

      late int width;
      late int height;
      await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes!);
        final frame = await codec.getNextFrame();
        width = frame.image.width;
        height = frame.image.height;
        frame.image.dispose();
        codec.dispose();
      });

      expect(width, 20);
      expect(height, 20);
    });

    testWidgets('throws StateError when the key is not attached', (
      tester,
    ) async {
      final key = GlobalKey();

      await expectLater(cTakePicture(key), throwsStateError);
    });

    testWidgets('throws ArgumentError when the key is not on a boundary', (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(key: key, width: 10, height: 10),
        ),
      );

      await expectLater(cTakePicture(key), throwsArgumentError);
    });

    testWidgets('rejects a non-positive pixel ratio', (tester) async {
      final key = GlobalKey();
      await _pumpBoundary(tester, key);

      await expectLater(
        cTakePicture(key, pixelRatio: 0),
        throwsArgumentError,
      );
    });
  });
}
