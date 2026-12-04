import 'package:flutter/material.dart';
import 'package:flutter_custom_utils/flutter_custom_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: child,
    ),
  );
}

void main() {
  group('padding extensions', () {
    testWidgets('cPadAll applies uniform padding', (tester) async {
      await _pump(tester, const Text('x').cPadAll(8));

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, const EdgeInsets.all(8));
    });

    testWidgets('cPadSymmetric applies horizontal and vertical padding', (
      tester,
    ) async {
      await _pump(tester, const Text('x').cPadSymmetric(h: 4, v: 6));

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(
        padding.padding,
        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      );
    });

    testWidgets('cPadOnly applies per-side padding', (tester) async {
      await _pump(tester, const Text('x').cPadOnly(l: 1, t: 2, r: 3, b: 4));

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(
        padding.padding,
        const EdgeInsets.only(left: 1, top: 2, right: 3, bottom: 4),
      );
    });

    testWidgets('cPadZero applies zero padding', (tester) async {
      await _pump(tester, const Text('x').cPadZero);

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, EdgeInsets.zero);
    });
  });

  group('margin extensions', () {
    testWidgets('cMargAll applies uniform margin', (tester) async {
      await _pump(tester, const Text('x').cMargAll(8));

      final container = tester.widget<Container>(find.byType(Container));
      expect(container.margin, const EdgeInsets.all(8));
    });

    testWidgets('cMargSymmetric applies horizontal and vertical margin', (
      tester,
    ) async {
      await _pump(tester, const Text('x').cMargSymmetric(h: 4, v: 6));

      final container = tester.widget<Container>(find.byType(Container));
      expect(
        container.margin,
        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      );
    });

    testWidgets('cMargOnly applies per-side margin', (tester) async {
      await _pump(tester, const Text('x').cMargOnly(l: 1, t: 2, r: 3, b: 4));

      final container = tester.widget<Container>(find.byType(Container));
      expect(
        container.margin,
        const EdgeInsets.only(left: 1, top: 2, right: 3, bottom: 4),
      );
    });

    testWidgets('cMargZero applies zero margin', (tester) async {
      await _pump(tester, const Text('x').cMargZero);

      final container = tester.widget<Container>(find.byType(Container));
      expect(container.margin, EdgeInsets.zero);
    });
  });

  group('clip extensions', () {
    testWidgets('cClipAll applies a uniform radius', (tester) async {
      await _pump(tester, const Text('x').cClipAll(12));

      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clip.borderRadius, BorderRadius.circular(12));
    });

    testWidgets('cClipHorizontal applies left and right radii', (tester) async {
      await _pump(tester, const Text('x').cClipHorizontal(l: 4, r: 8));

      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(
        clip.borderRadius,
        BorderRadius.horizontal(
          left: const Radius.circular(4),
          right: const Radius.circular(8),
        ),
      );
    });

    testWidgets('cClipVertical applies top and bottom radii', (tester) async {
      await _pump(tester, const Text('x').cClipVertical(t: 4, b: 8));

      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(
        clip.borderRadius,
        BorderRadius.vertical(
          top: const Radius.circular(4),
          bottom: const Radius.circular(8),
        ),
      );
    });

    testWidgets('cClipOnly applies per-corner radii', (tester) async {
      await _pump(
        tester,
        const Text('x').cClipOnly(tl: 1, tr: 2, bl: 3, br: 4),
      );

      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(
        clip.borderRadius,
        const BorderRadius.only(
          topLeft: Radius.circular(1),
          topRight: Radius.circular(2),
          bottomLeft: Radius.circular(3),
          bottomRight: Radius.circular(4),
        ),
      );
    });
  });

  group('visibility and effects', () {
    testWidgets('cVisible controls visibility', (tester) async {
      await _pump(tester, const Text('x').cVisible(false));

      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);
    });

    testWidgets('cOpacity sets the opacity', (tester) async {
      await _pump(tester, const Text('x').cOpacity(0.3));

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 0.3);
    });

    testWidgets('cAbsorb controls pointer absorption', (tester) async {
      await _pump(tester, const Text('x').cAbsorb(true));

      final absorb = tester.widget<AbsorbPointer>(find.byType(AbsorbPointer));
      expect(absorb.absorbing, isTrue);
    });

    testWidgets('cShadow wraps the widget in a PhysicalModel', (tester) async {
      await _pump(
        tester,
        const SizedBox(width: 10, height: 10).cShadow(
          elevation: 4,
          color: Colors.red,
        ),
      );

      final model = tester.widget<PhysicalModel>(find.byType(PhysicalModel));
      expect(model.elevation, 4);
      expect(model.color, Colors.red);
    });
  });

  group('position and sizing', () {
    testWidgets('cToCenter wraps the widget in a Center', (tester) async {
      await _pump(tester, const Text('x').cToCenter);

      expect(find.byType(Center), findsOneWidget);
    });

    testWidgets('cAlignment sets the alignment', (tester) async {
      await _pump(tester, const Text('x').cAlignment(Alignment.bottomRight));

      final align = tester.widget<Align>(find.byType(Align));
      expect(align.alignment, Alignment.bottomRight);
    });

    testWidgets('cPosition positions a widget in a Stack', (tester) async {
      await _pump(
        tester,
        Stack(
          children: [
            const SizedBox(width: 10, height: 10).cPosition(t: 1, l: 2),
          ],
        ),
      );

      final positioned = tester.widget<Positioned>(find.byType(Positioned));
      expect(positioned.top, 1);
      expect(positioned.left, 2);
    });

    testWidgets('cExpanded sets the flex factor', (tester) async {
      await _pump(
        tester,
        Row(
          children: [
            const SizedBox(width: 10, height: 10).cExpanded(2),
          ],
        ),
      );

      final expanded = tester.widget<Expanded>(find.byType(Expanded));
      expect(expanded.flex, 2);
    });

    testWidgets('cSizedBox sets width and height', (tester) async {
      await _pump(tester, const Text('x').cSizedBox(10, 20));

      final box = tester.widget<SizedBox>(find.byType(SizedBox));
      expect(box.height, 10);
      expect(box.width, 20);
    });

    testWidgets('cAspectRatio sets the aspect ratio', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 100,
          height: 100,
          child: Text('x'),
        ).cAspectRatio(2),
      );

      final aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspect.aspectRatio, 2);
    });

    testWidgets('cToSliver wraps the widget in a SliverToBoxAdapter', (
      tester,
    ) async {
      await _pump(
        tester,
        CustomScrollView(
          slivers: [
            const Text('x').cToSliver,
          ],
        ),
      );

      expect(find.byType(SliverToBoxAdapter), findsOneWidget);
    });

    test('cPreferSize sets the preferred size', () {
      final widget = const Text('x').cPreferSize(56);

      expect(widget.preferredSize, const Size.fromHeight(56));
    });
  });

  group('hero and banner', () {
    testWidgets('cHero sets the tag', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const Text('x').cHero('tag'),
        ),
      );

      final hero = tester.widget<Hero>(find.byType(Hero));
      expect(hero.tag, 'tag');
    });

    testWidgets('cBanner adds a banner', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: const SizedBox(width: 100, height: 100).cBanner(
            location: BannerLocation.topStart,
            message: 'New',
            color: Colors.red,
          ),
        ),
      );

      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, 'New');
      expect(banner.location, BannerLocation.topStart);
    });

    testWidgets('cBanner returns the original widget when disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: const SizedBox(width: 100, height: 100).cBanner(
            disable: true,
            location: BannerLocation.topStart,
            message: 'New',
            color: Colors.red,
          ),
        ),
      );

      expect(find.byType(Banner), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });
  });
}
