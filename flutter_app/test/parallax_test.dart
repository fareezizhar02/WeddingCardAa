import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_invitation/widgets/parallax.dart';

void main() {
  const near = Key('near'), far = Key('far'), page = Key('page');

  Future<void> pump(WidgetTester tester, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: const SingleChildScrollView(
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox.square(key: page, dimension: 50),
                      Parallax(
                        depth: 0.5,
                        child: SizedBox.square(key: near, dimension: 50),
                      ),
                      Parallax(
                        depth: -0.5,
                        limit: 40,
                        child: SizedBox.square(key: far, dimension: 50),
                      ),
                    ],
                  ),
                  SizedBox(height: 3000),
                ],
              ),
            ),
          ),
        ),
      );

  Future<void> scrollTo(WidgetTester tester, double to) async {
    tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(to);
    await tester.pump();
  }

  Future<List<double>> scroll(WidgetTester tester, double to) async {
    await scrollTo(tester, to);
    return [
      for (final key in [page, near, far])
        tester.getTopLeft(find.byKey(key)).dy,
    ];
  }

  testWidgets('layers move at their own speed and stay within the limit', (
    tester,
  ) async {
    await pump(tester);
    expect(await scroll(tester, 0), [0, 0, 0]);
    expect(await scroll(tester, 60), [-60, -90, -30]);
    expect(await scroll(tester, 200), [-200, -300, -160]);
    expect(await scroll(tester, 0), [0, 0, 0]);
  });

  testWidgets('buttons can be tapped where they are shown', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 300),
              Parallax(
                depth: 0.5,
                takesTaps: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: const SizedBox.square(key: near, dimension: 200),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    await scrollTo(tester, 100);
    await tester.tapAt(tester.getCenter(find.byKey(near)));
    expect(taps, 1);
  });

  testWidgets('nothing drifts with reduced motion', (tester) async {
    await pump(tester, reduceMotion: true);
    expect(await scroll(tester, 200), [-200, -200, -200]);
  });
}
