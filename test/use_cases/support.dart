import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_animations/simple_animations.dart';

const oneSecond = Duration(seconds: 1);

/// Marks tests that describe promised behavior, which the package does not
/// deliver yet. Run them with `flutter test --run-skipped`.
const knownIssue = true;

Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

/// Matches animated values, ignoring rounding errors.
Matcher isAbout(double value) => closeTo(value, 0.001);

/// Displays an animated value, so that tests can read what a user would see.
class AnimatedValue extends StatelessWidget {
  const AnimatedValue(this.value, {super.key, this.child});

  final double value;
  final Widget? child;

  @override
  Widget build(BuildContext context) => child ?? const SizedBox();
}

/// Builder function for animations of a [double].
Widget showValue(BuildContext context, double value, Widget? child) =>
    AnimatedValue(value, child: child);

/// Returns the value that is currently visible.
double shownValue(WidgetTester tester) =>
    tester.widget<AnimatedValue>(find.byType(AnimatedValue)).value;

/// Widget using the [AnimationMixin]. Sets itself up with [init] and displays
/// the result of [value].
class MixinWidget extends StatefulWidget {
  const MixinWidget({super.key, required this.init, required this.value});

  final void Function(AnimationMixin<MixinWidget> state) init;
  final double Function() value;

  @override
  State<MixinWidget> createState() => _MixinWidgetState();
}

class _MixinWidgetState extends State<MixinWidget> with AnimationMixin {
  @override
  void initState() {
    widget.init(this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => AnimatedValue(widget.value());
}

/// Counts how often the visible value changes while [duration] passes in real
/// time. Limiting the frame rate depends on the real clock.
Future<int> countVisibleUpdates(WidgetTester tester, Duration duration) async {
  var updates = 0;
  await tester.runAsync(() async {
    var last = shownValue(tester);
    final watch = Stopwatch()..start();
    while (watch.elapsed < duration) {
      await Future<void>.delayed(ms(5));
      await tester.pump(ms(5));
      final value = shownValue(tester);
      if (value != last) {
        updates++;
        last = value;
      }
    }
  });
  return updates;
}
