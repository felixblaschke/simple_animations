import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

const squareColor = Colors.tealAccent;

/// Calls the [builder] with the seconds that passed since the scene started.
class const Clock({
  required final int seconds,
  required final Widget Function(double time) builder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlayAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: seconds.toDouble()),
    duration: Duration(seconds: seconds),
    builder: (context, time, _) => builder(time),
  );
}

class const Label(
  final String text, {
  final Color color = Colors.white,
  final double size = 20,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: color, fontSize: size, fontWeight: .w700),
  );
}

Widget box(double size, {Color color = squareColor}) =>
    Container(width: size, height: size, color: color);

/// Shows two examples next to each other.
class const PairScene({
  required final (String, Widget) left,
  required final (String, Widget) right,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: .spaceEvenly,
    children: [
      for (final (label, child) in [left, right])
        Column(
          mainAxisAlignment: .center,
          children: [
            SizedBox(width: 160, height: 160, child: Center(child: child)),
            const SizedBox(height: 14),
            Label(label),
          ],
        ),
    ],
  );
}

/// A square that moves along a line, next to its [name].
class const Lane({
  required final String name,

  /// 0.0 is on the left and 1.0 is on the right side.
  required final double position,
  final Color color = squareColor,
  super.key,
}) extends StatelessWidget {
  static const _square = 28.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Row(
      children: [
        SizedBox(width: 210, child: Label(name)),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              clipBehavior: .none,
              alignment: .centerLeft,
              children: [
                Container(height: 3, color: Colors.white24),
                Transform.translate(
                  offset: Offset(
                    position * (constraints.maxWidth - _square),
                    0,
                  ),
                  child: box(_square, color: color),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
