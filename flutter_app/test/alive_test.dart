import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_invitation/widgets/alive.dart';

void main() {
  late double seconds;

  Future<void> pump(WidgetTester tester, {bool reduceMotion = false}) async {
    seconds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(800, 600),
            disableAnimations: reduceMotion,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Alive(
                  builder: (context, value, _) {
                    seconds = value;
                    return const SizedBox.square(dimension: 50);
                  },
                ),
                const SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> second(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('moves on screen, rests off screen, then carries on', (
    tester,
  ) async {
    await pump(tester);
    await second(tester);
    final before = seconds;
    expect(before, greaterThan(0.8));

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(1000);
    await second(tester);
    expect(seconds, before);
    expect(tester.binding.hasScheduledFrame, isFalse);

    position.jumpTo(0);
    await second(tester);
    expect(seconds, inInclusiveRange(before + 0.8, before + 1));
  });

  testWidgets('stays still with reduced motion', (tester) async {
    await pump(tester, reduceMotion: true);
    await second(tester);
    expect(seconds, 0);
  });
}
