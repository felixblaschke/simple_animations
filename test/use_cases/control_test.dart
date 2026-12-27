import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_animations/simple_animations.dart';

import 'support.dart';

void main() {
  /// Calls of the lifecycle callbacks.
  final events = <String>[];

  /// Calls of the [AnimationStatusListener].
  final statuses = <AnimationStatus>[];

  setUp(() {
    events.clear();
    statuses.clear();
  });

  Widget animation(
    Control control, {
    double startPosition = 0.0,
    Duration duration = oneSecond,
  }) => CustomAnimationBuilder<double>(
    control: control,
    startPosition: startPosition,
    tween: Tween(begin: 0.0, end: 1.0),
    duration: duration,
    onStarted: () => events.add('started'),
    onCompleted: () => events.add('completed'),
    animationStatusListener: statuses.add,
    builder: showValue,
  );

  group('Control', () {
    testWidgets('stop pauses and play continues from there', (tester) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(300));

      await tester.pumpWidget(animation(Control.stop));
      await tester.pump(oneSecond * 5);
      expect(shownValue(tester), isAbout(0.3));

      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(400));
      expect(shownValue(tester), isAbout(0.7));
    });

    testWidgets('playReverse turns around at the current position', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(600));

      await tester.pumpWidget(animation(Control.playReverse));
      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(0.4));

      await tester.pump(oneSecond);
      expect(shownValue(tester), 0.0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('playFromStart rewinds and plays to the end', (tester) async {
      await tester.pumpWidget(animation(Control.stop, startPosition: 0.8));

      await tester.pumpWidget(animation(Control.playFromStart));
      await tester.pump(ms(100));
      expect(shownValue(tester), isAbout(0.1));

      await tester.pump(oneSecond);
      expect(shownValue(tester), 1.0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('playReverseFromEnd jumps to the end and plays back', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.stop, startPosition: 0.2));

      await tester.pumpWidget(animation(Control.playReverseFromEnd));
      await tester.pump(ms(100));
      expect(shownValue(tester), isAbout(0.9));

      await tester.pump(oneSecond);
      expect(shownValue(tester), 0.0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('loop continues endlessly from the current position', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.stop, startPosition: 0.5));

      await tester.pumpWidget(animation(Control.loop));
      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(0.7));

      await tester.pump(ms(500));
      expect(shownValue(tester), isAbout(0.2));

      await tester.pump(oneSecond * 9);
      expect(shownValue(tester), isAbout(0.2));
    });

    testWidgets('mirror keeps its direction when the duration changes', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.mirror));
      await tester.pump(ms(1400));
      expect(shownValue(tester), isAbout(0.6));

      // It is on the way back and continues to do so, but slower.
      await tester.pumpWidget(
        animation(Control.mirror, duration: oneSecond * 10),
      );
      await tester.pump(oneSecond);
      expect(shownValue(tester), isAbout(0.5));

      // The way back ends with the first frame after its duration.
      await tester.pump(oneSecond * 5);
      await tester.pump(ms(1));
      await tester.pump(oneSecond * 3);
      expect(shownValue(tester), isAbout(0.3));

      await tester.pump(oneSecond * 9);
      expect(shownValue(tester), isAbout(0.8));

      // Turning around is not reported as the end of the animation.
      expect(events, ['started']);
      expect(statuses, [
        AnimationStatus.forward,
        AnimationStatus.reverse,
        AnimationStatus.forward,
        AnimationStatus.reverse,
      ]);
    });

    testWidgets('mirror can be paused and resumed', (tester) async {
      await tester.pumpWidget(animation(Control.mirror));
      await tester.pump(ms(300));

      await tester.pumpWidget(animation(Control.stop));
      await tester.pump(oneSecond);
      expect(shownValue(tester), isAbout(0.3));

      await tester.pumpWidget(animation(Control.mirror));
      await tester.pump(ms(600));
      expect(shownValue(tester), isAbout(0.9));

      await tester.pump(ms(300));
      expect(shownValue(tester), isAbout(0.8));
    });
  });

  group('Delay', () {
    Widget delayed(Control control) => CustomAnimationBuilder<double>(
      control: control,
      delay: oneSecond,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: oneSecond,
      builder: showValue,
    );

    testWidgets('applies to the initial control', (tester) async {
      await tester.pumpWidget(delayed(Control.playReverseFromEnd));
      await tester.pump(ms(900));
      expect(shownValue(tester), 0.0);

      await tester.pump(ms(100));
      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(0.8));
    });

    testWidgets('is skipped when the control changes', (tester) async {
      await tester.pumpWidget(delayed(Control.stop));
      await tester.pump(ms(500));

      await tester.pumpWidget(delayed(Control.playFromStart));
      await tester.pump(ms(400));
      expect(shownValue(tester), isAbout(0.4));

      // The delay is not applied later on.
      await tester.pump(ms(300));
      await tester.pump(ms(100));
      expect(shownValue(tester), isAbout(0.8));
    });
  });

  group('Start position', () {
    testWidgets('defines where the animation begins', (tester) async {
      await tester.pumpWidget(animation(Control.play, startPosition: 0.5));
      expect(shownValue(tester), 0.5);

      await tester.pump(ms(200));
      expect(shownValue(tester), isAbout(0.7));
    });

    test('must be between 0.0 and 1.0', () {
      expect(
        () => animation(Control.play, startPosition: -0.1),
        throwsAssertionError,
      );
      expect(
        () => animation(Control.play, startPosition: 1.1),
        throwsAssertionError,
      );
    });
  });

  group('Lifecycle', () {
    testWidgets('is reported for each run', (tester) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(1001));
      expect(events, ['started', 'completed']);

      await tester.pumpWidget(animation(Control.playReverse));
      await tester.pump(ms(1001));
      expect(events, ['started', 'completed', 'started', 'completed']);
      expect(statuses, [
        AnimationStatus.forward,
        AnimationStatus.completed,
        AnimationStatus.reverse,
        AnimationStatus.dismissed,
      ]);
    });

    testWidgets('never completes for endless animations', (tester) async {
      for (final control in [Control.loop, Control.mirror]) {
        await tester.pumpWidget(const SizedBox());
        events.clear();

        await tester.pumpWidget(animation(control));
        for (var i = 0; i < 50; i++) {
          await tester.pump(ms(100));
        }
        expect(events, ['started']);
      }
    });

    testWidgets('does not start for a stopped animation', (tester) async {
      await tester.pumpWidget(animation(Control.stop));
      await tester.pump(oneSecond);
      expect(events, isEmpty);
    });

    testWidgets('completes when the animation is stopped', (tester) async {
      for (final control in [Control.playFromStart, Control.loop]) {
        await tester.pumpWidget(const SizedBox());
        events.clear();

        await tester.pumpWidget(animation(control));
        await tester.pump(ms(500));
        expect(events, ['started']);

        await tester.pumpWidget(animation(Control.stop));
        await tester.pump(oneSecond);
        expect(events, ['started', 'completed']);
      }
    });

    testWidgets('is reported again when a stopped animation continues', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(500));
      await tester.pumpWidget(animation(Control.stop));
      events.clear();

      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(100));
      expect(events, ['started']);

      await tester.pump(ms(401));
      expect(events, ['started', 'completed']);
    });

    testWidgets('is reported for each run of an endless animation', (
      tester,
    ) async {
      for (final control in [Control.loop, Control.mirror]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(animation(Control.stop));
        events.clear();

        for (var run = 0; run < 3; run++) {
          await tester.pumpWidget(animation(control));
          await tester.pump(ms(300));
          await tester.pumpWidget(animation(Control.stop));
        }
        expect(events, [
          for (var run = 0; run < 3; run++) ...['started', 'completed'],
        ]);
      }
    });

    testWidgets('is one run if the direction changes while playing', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(500));
      await tester.pumpWidget(animation(Control.playReverse));
      await tester.pump(ms(501));
      expect(events, ['started', 'completed']);
    });

    testWidgets('is not reported again when a finished animation rebuilds', (
      tester,
    ) async {
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(ms(1001));
      await tester.pumpWidget(animation(Control.play));
      await tester.pump(oneSecond);
      expect(events, ['started', 'completed']);
    });
  });
}
