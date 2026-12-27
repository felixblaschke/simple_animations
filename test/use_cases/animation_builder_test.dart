import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_animations/simple_animations.dart';

import 'support.dart';

typedef CreateAnimation = Widget Function({
  Key? key,
  Animatable<double>? tween,
  Duration duration,
  Curve curve,
  int? fps,
  Widget? child,
});

final builders = <String, CreateAnimation>{
  'PlayAnimationBuilder': play,
  'LoopAnimationBuilder':
      ({key, tween, duration = oneSecond, curve = Curves.linear, fps, child}) =>
          LoopAnimationBuilder(
            key: key,
            tween: tween ?? Tween(begin: 0.0, end: 1.0),
            duration: duration,
            curve: curve,
            fps: fps,
            builder: showValue,
            child: child,
          ),
  'MirrorAnimationBuilder':
      ({key, tween, duration = oneSecond, curve = Curves.linear, fps, child}) =>
          MirrorAnimationBuilder(
            key: key,
            tween: tween ?? Tween(begin: 0.0, end: 1.0),
            duration: duration,
            curve: curve,
            fps: fps,
            builder: showValue,
            child: child,
          ),
  'CustomAnimationBuilder':
      ({key, tween, duration = oneSecond, curve = Curves.linear, fps, child}) =>
          CustomAnimationBuilder(
            key: key,
            tween: tween ?? Tween(begin: 0.0, end: 1.0),
            duration: duration,
            curve: curve,
            fps: fps,
            builder: showValue,
            child: child,
          ),
};

Widget play({
  Key? key,
  Animatable<double>? tween,
  Duration duration = oneSecond,
  Curve curve = Curves.linear,
  int? fps,
  Widget? child,
  Duration delay = .zero,
  VoidCallback? onStarted,
  VoidCallback? onCompleted,
}) => PlayAnimationBuilder(
  key: key,
  tween: tween ?? Tween(begin: 0.0, end: 1.0),
  duration: duration,
  curve: curve,
  fps: fps,
  delay: delay,
  onStarted: onStarted,
  onCompleted: onCompleted,
  builder: showValue,
  child: child,
);

void main() {
  for (final MapEntry(key: name, value: animation) in builders.entries) {
    group(name, () {
      testWidgets('starts on its own and animates the tween', (tester) async {
        await tester.pumpWidget(
          animation(tween: Tween(begin: 100.0, end: 200.0)),
        );
        expect(shownValue(tester), 100.0);

        await tester.pump(ms(250));
        expect(shownValue(tester), isAbout(125));

        await tester.pump(ms(500));
        expect(shownValue(tester), isAbout(175));
      });

      testWidgets('moves along the curve', (tester) async {
        await tester.pumpWidget(animation(curve: Curves.easeIn));
        await tester.pump(ms(500));
        expect(shownValue(tester), isAbout(Curves.easeIn.transform(0.5)));
      });

      testWidgets('shows the child without rebuilding it', (tester) async {
        var childBuilds = 0;
        await tester.pumpWidget(
          animation(
            child: Builder(
              builder: (context) {
                childBuilds++;
                return const SizedBox(key: ValueKey('child'));
              },
            ),
          ),
        );
        for (var i = 0; i < 10; i++) {
          await tester.pump(ms(50));
        }

        expect(shownValue(tester), isAbout(0.5));
        expect(find.byKey(const ValueKey('child')), findsOneWidget);
        expect(childBuilds, 1);
      });

      testWidgets('limits the frame rate', (tester) async {
        const duration = Duration(seconds: 60);
        await tester.pumpWidget(animation(duration: duration, fps: 10));
        final updates = await countVisibleUpdates(tester, ms(600));

        // 6 updates in 600 ms, plus the first one that happens immediately.
        expect(updates, inInclusiveRange(2, 8));
      });

      testWidgets('is not disturbed when its parent rebuilds', (tester) async {
        await tester.pumpWidget(animation());
        await tester.pump(ms(200));

        await tester.pumpWidget(animation());
        expect(shownValue(tester), isAbout(0.2));

        await tester.pump(ms(300));
        expect(shownValue(tester), isAbout(0.5));
      });

      testWidgets('adapts to a new tween while running', (tester) async {
        await tester.pumpWidget(animation());
        await tester.pump(ms(200));

        await tester.pumpWidget(animation(tween: Tween(begin: 0, end: 100)));
        expect(shownValue(tester), isAbout(20));

        await tester.pump(ms(300));
        expect(shownValue(tester), isAbout(50));
      });

      testWidgets('adapts to a new curve while running', (tester) async {
        await tester.pumpWidget(animation());
        await tester.pump(ms(200));

        await tester.pumpWidget(animation(curve: Curves.easeIn));
        expect(shownValue(tester), isAbout(Curves.easeIn.transform(0.2)));
      });

      testWidgets('adapts to a new duration while running', (tester) async {
        await tester.pumpWidget(animation());
        await tester.pump(ms(200));

        await tester.pumpWidget(animation(duration: oneSecond * 10));
        expect(shownValue(tester), isAbout(0.2));

        await tester.pump(oneSecond);
        expect(shownValue(tester), isAbout(0.3));
      });

      testWidgets('can be removed while running', (tester) async {
        await tester.pumpWidget(animation());
        await tester.pump(ms(200));

        await tester.pumpWidget(const SizedBox());
        await tester.pump(oneSecond);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('PlayAnimationBuilder', () {
    testWidgets('plays once and stays at the end', (tester) async {
      await tester.pumpWidget(play());
      await tester.pump(ms(1001));
      expect(shownValue(tester), 1.0);

      await tester.pump(oneSecond * 5);
      expect(shownValue(tester), 1.0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('waits for the delay', (tester) async {
      await tester.pumpWidget(play(delay: oneSecond));
      await tester.pump(ms(900));
      expect(shownValue(tester), 0.0);

      await tester.pump(ms(100));
      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.5));
    });

    testWidgets('keeps waiting for the delay when its parent rebuilds', (
      tester,
    ) async {
      await tester.pumpWidget(play(delay: oneSecond));
      await tester.pump(ms(100));

      await tester.pumpWidget(play(delay: oneSecond));
      await tester.pump(ms(500));
      expect(shownValue(tester), 0.0);

      await tester.pump(ms(400));
      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.5));
    });

    testWidgets('starts immediately when the delay gets removed', (
      tester,
    ) async {
      await tester.pumpWidget(play(delay: oneSecond * 10));
      await tester.pump(oneSecond);
      expect(shownValue(tester), 0.0);

      await tester.pumpWidget(play());
      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.5));

      await tester.pump(oneSecond * 10);
      expect(shownValue(tester), 1.0);
    });

    testWidgets('can be removed while waiting for the delay', (tester) async {
      await tester.pumpWidget(play(delay: oneSecond));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(oneSecond * 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reports start and completion once', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        play(
          delay: oneSecond,
          onStarted: () => events.add('started'),
          onCompleted: () => events.add('completed'),
        ),
      );
      await tester.pump(ms(900));
      expect(events, isEmpty);

      await tester.pump(ms(100));
      await tester.pump(ms(500));
      expect(events, ['started']);

      await tester.pump(ms(501));
      await tester.pump(oneSecond);
      expect(events, ['started', 'completed']);
    });

    testWidgets('reaches the end with a limited frame rate', (tester) async {
      await tester.pumpWidget(play(fps: 8));
      for (var i = 0; i < 100; i++) {
        await tester.pump(ms(16));
      }
      expect(shownValue(tester), 1.0);
    });

    testWidgets('is recycled without a key and restarts with a new key', (
      tester,
    ) async {
      await tester.pumpWidget(play());
      await tester.pump(ms(600));

      await tester.pumpWidget(play());
      expect(shownValue(tester), isAbout(0.6));

      await tester.pumpWidget(play(key: const ValueKey('other')));
      expect(shownValue(tester), 0.0);
    });
  });

  testWidgets('LoopAnimationBuilder starts over after each round', (
    tester,
  ) async {
    await tester.pumpWidget(builders['LoopAnimationBuilder']!());
    await tester.pump(ms(900));
    expect(shownValue(tester), isAbout(0.9));

    await tester.pump(ms(300));
    expect(shownValue(tester), isAbout(0.2));

    await tester.pump(oneSecond * 7);
    expect(shownValue(tester), isAbout(0.2));
  });

  group('MirrorAnimationBuilder', () {
    final mirror = builders['MirrorAnimationBuilder']!;

    testWidgets('plays back and forth', (tester) async {
      await tester.pumpWidget(mirror());
      await tester.pump(ms(900));
      expect(shownValue(tester), isAbout(0.9));

      await tester.pump(ms(300));
      expect(shownValue(tester), isAbout(0.8));

      await tester.pump(oneSecond);
      expect(shownValue(tester), isAbout(0.2));

      await tester.pump(ms(100));
      expect(shownValue(tester), isAbout(0.3));
    });

    testWidgets('keeps its direction when its parent rebuilds', (tester) async {
      await tester.pumpWidget(mirror());
      await tester.pump(ms(1400));
      expect(shownValue(tester), isAbout(0.6));

      await tester.pumpWidget(mirror());
      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(0.4));
    });

    for (final (direction, start, before, after) in [
      ('forth', 400, 0.4, 0.6),
      ('back', 1400, 0.6, 0.4),
    ]) {
      testWidgets('keeps its pace on the way $direction when the duration '
          'changes to zero', (tester) async {
        await tester.pumpWidget(mirror());
        await tester.pump(ms(start));
        expect(shownValue(tester), isAbout(before));

        await tester.pumpWidget(mirror(duration: Duration.zero));
        await tester.pump(ms(200));
        expect(shownValue(tester), isAbout(after));

        await tester.pump(oneSecond * 2);
        expect(shownValue(tester), isAbout(after));

        await tester.pumpWidget(mirror());
        await tester.pump(oneSecond * 2);
        expect(shownValue(tester), isAbout(after));
      });
    }

    testWidgets('turns around when the duration changes to zero while it '
        'adapts to a new duration', (tester) async {
      await tester.pumpWidget(mirror());
      await tester.pump(ms(1400));
      await tester.pumpWidget(mirror(duration: oneSecond * 2));
      await tester.pumpWidget(mirror(duration: Duration.zero));

      // The way back takes 1.2 seconds.
      await tester.pump(ms(600));
      expect(shownValue(tester), isAbout(0.3));
      await tester.pump(ms(600));
      await tester.pump(ms(1));
      await tester.pump(oneSecond);
      expect(shownValue(tester), closeTo(0.5, 0.01));
    });
  });
}
