import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _pumpContext(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  double devicePixelRatio = 2,
  Brightness brightness = Brightness.light,
  Color? iconColor,
}) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      themeAnimationDuration: Duration.zero,
      theme: ThemeData(
        brightness: brightness,
        iconTheme: IconThemeData(color: iconColor),
      ),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          devicePixelRatio: devicePixelRatio,
        ),
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );
  return captured;
}

void main() {
  group('size and media query', () {
    testWidgets('exposes size, width, and height', (tester) async {
      final context = await _pumpContext(tester, size: const Size(320, 640));

      expect(context.cSize, const Size(320, 640));
      expect(context.cWidth, 320);
      expect(context.cHeight, 640);
      expect(context.cDevicePixelRatio, 2);
      expect(getSize(context), const Size(320, 640));
      expect(mQuery(context).size, const Size(320, 640));
    });

    testWidgets('detects orientation', (tester) async {
      final portrait = await _pumpContext(tester, size: const Size(400, 800));
      expect(portrait.cOrient, Orientation.portrait);
      expect(portrait.cIsPort, isTrue);
      expect(portrait.cIsLand, isFalse);

      final landscape = await _pumpContext(tester, size: const Size(800, 400));
      expect(landscape.cOrient, Orientation.landscape);
      expect(landscape.cIsLand, isTrue);
      expect(landscape.cIsPort, isFalse);
    });

    testWidgets('detects tablets by shortest side', (tester) async {
      final phone = await _pumpContext(tester, size: const Size(400, 800));
      expect(phone.cIsTablet, isFalse);

      final tablet = await _pumpContext(tester, size: const Size(700, 1000));
      expect(tablet.cIsTablet, isTrue);
    });
  });

  group('theme', () {
    testWidgets('exposes theme data and brightness', (tester) async {
      final light = await _pumpContext(tester);
      expect(light.cTheme.brightness, Brightness.light);
      expect(light.cIsDarkMode, isFalse);

      final dark = await _pumpContext(tester, brightness: Brightness.dark);
      expect(dark.cTheme.brightness, Brightness.dark);
      expect(dark.cIsDarkMode, isTrue);
    });

    testWidgets('exposes icon and text themes', (tester) async {
      final context = await _pumpContext(tester, iconColor: Colors.red);

      expect(context.cIconColor, Colors.red);
      expect(context.cTextTheme, context.cTheme.textTheme);
    });
  });
}
