import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_animations/simple_animations.dart';

import 'support.dart';

void main() {
  group('AnimationMixin', () {
    testWidgets('provides a controller that updates the widget', (
      tester,
    ) async {
      late AnimationController controller;
      await tester.pumpWidget(
        MixinWidget(
          init: (state) => controller = state.controller..play(),
          value: () => controller.value,
        ),
      );
      expect(shownValue(tester), 0.0);

      // Preconfigured with a duration of one second.
      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.5));
    });

    testWidgets('runs many controllers independently', (tester) async {
      late AnimationController slow;
      late AnimationController fast;
      await tester.pumpWidget(
        MixinWidget(
          init: (state) {
            slow = state.createController()..play(duration: oneSecond * 10);
            fast = state.createController()..mirror(duration: oneSecond);
          },
          value: () => slow.value * 100 + fast.value,
        ),
      );

      await tester.pump(ms(1400));
      expect(slow.value, isAbout(0.14));
      expect(fast.value, isAbout(0.6));
      expect(shownValue(tester), isAbout(14.6));

      slow.stop();
      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(14.4));
    });

    testWidgets('disposes all controllers', (tester) async {
      final controllers = <AnimationController>[];
      await tester.pumpWidget(
        MixinWidget(
          init: (state) => controllers.addAll([
            state.controller..loop(),
            state.createController()..mirror(),
            state.createController(),
          ]),
          value: () => 0,
        ),
      );
      await tester.pumpWidget(const SizedBox());

      for (final controller in controllers) {
        expect(() {
          controller.forward();
        }, throwsAssertionError);
      }
    });

    testWidgets('limits rebuilds of a controller', (tester) async {
      late AnimationController controller;
      await tester.pumpWidget(
        MixinWidget(
          init: (state) =>
              controller = state.createController(fps: 10)
                ..play(duration: oneSecond * 60),
          value: () => controller.value,
        ),
      );
      final updates = await countVisibleUpdates(tester, ms(600));
      expect(updates, inInclusiveRange(2, 8));
    });

    testWidgets('limits the frame rate when the value is changed by hand', (
      tester,
    ) async {
      late AnimationController controller;
      var builds = 0;
      await tester.pumpWidget(
        MixinWidget(
          init: (state) => controller = state.createController(fps: 1),
          value: () {
            builds++;
            return controller.value;
          },
        ),
      );
      builds = 0;

      // For example, while the user drags something.
      for (var i = 1; i <= 20; i++) {
        controller.value = i / 100;
        await tester.pump();
      }
      expect(builds, 1);
    });

    testWidgets('lets unbounded controllers leave the default range', (
      tester,
    ) async {
      late AnimationController controller;
      await tester.pumpWidget(
        MixinWidget(
          init: (state) =>
              controller = state.createController(unbounded: true)
                ..animateTo(500, duration: oneSecond),
          value: () => controller.value,
        ),
      );
      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(250));
    });

    testWidgets('does not start while tickers are disabled', (tester) async {
      late AnimationController controller;
      await tester.pumpWidget(
        TickerMode(
          enabled: false,
          child: MixinWidget(
            init: (state) => controller = state.controller..play(),
            value: () => controller.value,
          ),
        ),
      );
      await tester.pump(ms(500));
      expect(shownValue(tester), 0.0);
    });

    testWidgets('pauses when it is moved to a place with disabled tickers', (
      tester,
    ) async {
      late AnimationController controller;
      final animation = MixinWidget(
        key: GlobalKey(),
        init: (state) => controller = state.controller..play(),
        value: () => controller.value,
      );
      await tester.pumpWidget(animation);
      await tester.pump(ms(200));

      await tester.pumpWidget(TickerMode(enabled: false, child: animation));
      await tester.pump(ms(300));
      expect(shownValue(tester), isAbout(0.2));

      await tester.pumpWidget(animation);
      await tester.pump(ms(100));
      expect(shownValue(tester), greaterThan(0.2));
    });

    testWidgets('pauses while tickers are disabled', (tester) async {
      late AnimationController controller;
      final animation = MixinWidget(
        init: (state) => controller = state.controller..play(),
        value: () => controller.value,
      );
      Widget app({required bool enabled}) =>
          TickerMode(enabled: enabled, child: animation);

      await tester.pumpWidget(app(enabled: true));
      await tester.pump(ms(200));
      await tester.pumpWidget(app(enabled: false));
      await tester.pump(ms(300));
      expect(shownValue(tester), isAbout(0.2));

      await tester.pumpWidget(app(enabled: true));
      await tester.pump(ms(100));
      expect(shownValue(tester), greaterThan(0.2));
    });
  });

  group('AnimationController shortcuts', () {
    late AnimationController controller;

    Future<void> pumpController(WidgetTester tester, double value) =>
        tester.pumpWidget(
          MixinWidget(
            init: (state) => controller = state.controller..value = value,
            value: () => controller.value,
          ),
        );

    testWidgets('play() stops at the end', (tester) async {
      await pumpController(tester, 0.5);
      var isDone = false;
      controller.play(duration: oneSecond * 2).then((_) => isDone = true);
      await tester.pump();

      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.75));
      expect(isDone, isFalse);

      await tester.pump(oneSecond);
      expect(shownValue(tester), 1.0);
      expect(isDone, isTrue);
    });

    testWidgets('playReverse() stops at the start', (tester) async {
      await pumpController(tester, 0.5);
      controller.playReverse(duration: oneSecond * 2);
      await tester.pump();

      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.25));

      await tester.pump(oneSecond);
      expect(shownValue(tester), 0.0);
      expect(controller.isAnimating, isFalse);
    });

    testWidgets('loop() starts over again and again', (tester) async {
      await pumpController(tester, 0.0);
      controller.loop(duration: oneSecond * 2);
      await tester.pump();

      await tester.pump(ms(2500));
      expect(shownValue(tester), isAbout(0.25));
      await tester.pump(ms(2500));
      expect(shownValue(tester), isAbout(0.5));
    });

    testWidgets('mirror() plays back and forth', (tester) async {
      await pumpController(tester, 0.0);
      controller.mirror(duration: oneSecond * 2);
      await tester.pump();

      await tester.pump(ms(2500));
      expect(shownValue(tester), isAbout(0.75));
      await tester.pump(ms(2500));
      expect(shownValue(tester), isAbout(0.5));
    });

    testWidgets('remember the duration for the next call', (tester) async {
      await pumpController(tester, 0.0);
      for (final start in [
        controller.play,
        controller.playReverse,
        controller.loop,
        controller.mirror,
      ]) {
        controller.duration = oneSecond;
        start(duration: oneSecond * 7);
        controller.stop();
        expect(controller.duration, oneSecond * 7);
      }

      controller.value = 0.0;
      controller.play();
      await tester.pump();
      await tester.pump(oneSecond);
      expect(shownValue(tester), isAbout(1 / 7));
    });
  });
}
