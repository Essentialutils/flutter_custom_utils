import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _pumpHost(WidgetTester tester) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return captured;
}

void main() {
  tearDown(cCloseAlwaysOnTopAlert);

  testWidgets('shows and closes an always-on-top alert', (tester) async {
    final context = await _pumpHost(tester);

    cShowAlwaysOnTopAlert(
      context: context,
      title: 'Title',
      message: 'Message',
    );
    await tester.pump();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);

    cCloseAlwaysOnTopAlert();
    await tester.pump();

    expect(find.text('Title'), findsNothing);
    expect(find.text('Message'), findsNothing);
  });

  testWidgets('invokes the ok and cancel callbacks', (tester) async {
    final context = await _pumpHost(tester);
    var okCalled = 0;
    var cancelCalled = 0;

    cShowAlwaysOnTopAlert(
      context: context,
      message: 'Message',
      okText: 'Yes',
      ok: () => okCalled++,
      cancelText: 'No',
      cancel: () => cancelCalled++,
    );
    await tester.pump();

    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);

    await tester.tap(find.text('Yes'));
    await tester.pump();
    expect(okCalled, 1);

    await tester.tap(find.text('No'));
    await tester.pump();
    expect(cancelCalled, 1);

    cCloseAlwaysOnTopAlert();
  });

  testWidgets('replaces the previous alert when called again', (tester) async {
    final context = await _pumpHost(tester);

    cShowAlwaysOnTopAlert(context: context, message: 'First');
    await tester.pump();
    expect(find.text('First'), findsOneWidget);

    cShowAlwaysOnTopAlert(context: context, message: 'Second');
    await tester.pump();

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);

    cCloseAlwaysOnTopAlert();
  });

  testWidgets('uses the provided width on tablets', (tester) async {
    final context = await _pumpHost(tester);
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    cShowAlwaysOnTopAlert(
      context: context,
      message: 'Message',
      width: 500,
    );
    await tester.pump();

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(TopAlert),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(container.constraints?.maxWidth, 500);

    cCloseAlwaysOnTopAlert();
  });

  testWidgets('adapts its surface color to the active theme', (tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
        ),
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    cShowAlwaysOnTopAlert(context: captured, message: 'Message');
    await tester.pump();

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(TopAlert),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              (widget.decoration as BoxDecoration?)?.color != null,
        ),
      ),
    );
    final decoration =
        container.decoration! as BoxDecoration;
    final expected = Theme.of(captured).colorScheme.surface;
    expect(decoration.color, expected);
    expect(decoration.color, isNot(Colors.white));

    cCloseAlwaysOnTopAlert();
  });
}
