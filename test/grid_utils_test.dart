import 'package:flutter/widgets.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _contextFor(WidgetTester tester, Size size) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Builder(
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
  group('cGetResCrossCountGrid', () {
    testWidgets('fits as many columns as possible', (tester) async {
      final context = await _contextFor(tester, const Size(375, 800));

      expect(cGetResCrossCountGrid(context: context, width: 180), 2);
      expect(cGetResCrossCountGrid(context: context, width: 200), 1);
      expect(cGetResCrossCountGrid(context: context, width: 375), 1);
    });

    testWidgets('returns at least one column for narrow screens', (
      tester,
    ) async {
      final context = await _contextFor(tester, const Size(100, 800));

      expect(cGetResCrossCountGrid(context: context, width: 200), 1);
    });

    testWidgets('subtracts discardSize', (tester) async {
      final context = await _contextFor(tester, const Size(375, 800));

      expect(
        cGetResCrossCountGrid(context: context, width: 150, discardSize: 75),
        2,
      );
    });

    testWidgets('rejects invalid width and discardSize', (tester) async {
      final context = await _contextFor(tester, const Size(375, 800));

      expect(
        () => cGetResCrossCountGrid(context: context, width: 0),
        throwsArgumentError,
      );
      expect(
        () => cGetResCrossCountGrid(
          context: context,
          width: 200,
          discardSize: 400,
        ),
        throwsArgumentError,
      );
    });
  });

  group('cGetResGridRatio', () {
    testWidgets('keeps the design height and fills the computed column', (
      tester,
    ) async {
      final context = await _contextFor(tester, const Size(400, 800));

      // 400 / 200 = 2 columns, each 200 wide, height 100 -> ratio 2.
      expect(
        cGetResGridRatio(context: context, width: 200, height: 100),
        closeTo(2, 1e-9),
      );

      // 375 / 200 = 1 column, 375 wide, height 100 -> ratio 3.75.
      final narrow = await _contextFor(tester, const Size(375, 800));
      expect(
        cGetResGridRatio(context: narrow, width: 200, height: 100),
        closeTo(3.75, 1e-9),
      );
    });

    testWidgets('matches cGetResCrossCountGrid', (tester) async {
      final context = await _contextFor(tester, const Size(375, 800));
      const width = 180;
      const height = 165;

      final count = cGetResCrossCountGrid(context: context, width: width);
      final ratio = cGetResGridRatio(
        context: context,
        width: width,
        height: height,
      );

      expect(ratio, closeTo((375 / count) / height, 1e-9));
    });

    testWidgets('rejects invalid dimensions', (tester) async {
      final context = await _contextFor(tester, const Size(400, 800));

      expect(
        () => cGetResGridRatio(context: context, width: 0, height: 100),
        throwsArgumentError,
      );
      expect(
        () => cGetResGridRatio(context: context, width: 200, height: 0),
        throwsArgumentError,
      );
    });
  });

  group('cGetGridRatio', () {
    testWidgets('uses the available width and crossAxisCount', (tester) async {
      final context = await _contextFor(tester, const Size(400, 800));

      expect(
        cGetGridRatio(
          context: context,
          crossAxisCount: 2,
          width: 180,
          height: 100,
        ),
        closeTo(2, 1e-9),
      );
    });

    testWidgets('ignores width for backwards compatibility', (tester) async {
      final context = await _contextFor(tester, const Size(400, 800));

      final first = cGetGridRatio(
        context: context,
        crossAxisCount: 2,
        width: 180,
        height: 100,
      );
      final second = cGetGridRatio(
        context: context,
        crossAxisCount: 2,
        width: 999,
        height: 100,
      );

      expect(first, second);
    });

    testWidgets('rejects invalid crossAxisCount and height', (tester) async {
      final context = await _contextFor(tester, const Size(400, 800));

      expect(
        () => cGetGridRatio(
          context: context,
          crossAxisCount: 0,
          width: 180,
          height: 100,
        ),
        throwsArgumentError,
      );
      expect(
        () => cGetGridRatio(
          context: context,
          crossAxisCount: 2,
          width: 180,
          height: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
