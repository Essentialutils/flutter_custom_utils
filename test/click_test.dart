import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(home: Center(child: child));

Widget _hitTestableBox() => const SizedBox(
      width: 100,
      height: 100,
      child: ColoredBox(color: Colors.blue),
    );

void main() {
  testWidgets('calls onTap when tapped', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      _app(
        CClick(
          onTap: () => tapped++,
          child: _hitTestableBox(),
        ),
      ),
    );

    await tester.tap(find.byType(CClick));
    await tester.pump();

    expect(tapped, 1);
  });

  testWidgets('calls onLongPress when long-pressed', (tester) async {
    var longPressed = 0;
    await tester.pumpWidget(
      _app(
        CClick(
          onLongPress: () => longPressed++,
          child: _hitTestableBox(),
        ),
      ),
    );

    await tester.longPress(find.byType(CClick));
    await tester.pump();

    expect(longPressed, 1);
  });

  testWidgets('calls onDoubleTap when double-tapped', (tester) async {
    var doubleTapped = 0;
    await tester.pumpWidget(
      _app(
        CClick(
          onDoubleTap: () => doubleTapped++,
          child: _hitTestableBox(),
        ),
      ),
    );

    await tester.tap(find.byType(CClick));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(CClick));
    await tester.pump(const Duration(milliseconds: 300));

    expect(doubleTapped, 1);
  });

  testWidgets('reports hover enter and exit', (tester) async {
    bool? hovering;
    await tester.pumpWidget(
      _app(
        CClick(
          onHover: (value) => hovering = value,
          child: _hitTestableBox(),
        ),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: const Offset(1, 1));
    addTearDown(gesture.removePointer);
    await tester.pump();

    await gesture.moveTo(tester.getCenter(find.byType(CClick)));
    await tester.pump();
    expect(hovering, isTrue);

    await gesture.moveTo(const Offset(1, 1));
    await tester.pump();
    expect(hovering, isFalse);
  });

  testWidgets('uses the default click cursor', (tester) async {
    await tester.pumpWidget(
      _app(
        const CClick(
          child: SizedBox(width: 100, height: 100),
        ),
      ),
    );

    final region = tester.widget<MouseRegion>(
      find.descendant(
        of: find.byType(CClick),
        matching: find.byType(MouseRegion),
      ),
    );
    expect(region.cursor, SystemMouseCursors.click);
  });

  testWidgets('uses a custom cursor', (tester) async {
    await tester.pumpWidget(
      _app(
        const CClick(
          cursor: SystemMouseCursors.grab,
          child: SizedBox(width: 100, height: 100),
        ),
      ),
    );

    final region = tester.widget<MouseRegion>(
      find.descendant(
        of: find.byType(CClick),
        matching: find.byType(MouseRegion),
      ),
    );
    expect(region.cursor, SystemMouseCursors.grab);
  });
}
