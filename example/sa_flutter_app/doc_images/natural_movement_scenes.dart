import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';
import 'package:simple_animations/simple_animations.dart';

import 'scene_kit.dart';

/// Lets squares run against each other. All of them take the same time.
class const CurveRaceScene(final Map<String, Curve> curves, {super.key})
    extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .fromLTRB(30, 0, 70, 0),
    child: Clock(
      seconds: length.inSeconds,
      builder: (time) => Column(
        mainAxisAlignment: .center,
        children: [
          for (final (i, MapEntry(key: name, value: curve))
              in curves.entries.indexed)
            Lane(
              name: name,
              position: curve.transform(((time - 0.6) / 2).clamp(0, 1)),
              color: i == 0 ? squareColor : brandColors[i % 6],
            ),
        ],
      ),
    ),
  );
}

/// Draws the graphs of two curves while a square follows them.
class const CurveGraphScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) {
      final progress = ((time - 0.5) / 2.5).clamp(0.0, 1.0);
      return Row(
        mainAxisAlignment: .spaceEvenly,
        children: [
          _panel('linear', Curves.linear, progress),
          _panel('easeInOut', Curves.easeInOut, progress),
        ],
      );
    },
  );

  Widget _panel(String name, Curve curve, double progress) => Column(
    mainAxisAlignment: .center,
    children: [
      Label(name),
      const SizedBox(height: 16),
      Row(
        spacing: 24,
        children: [
          CustomPaint(
            size: const Size(180, 150),
            painter: _GraphPainter(curve: curve, progress: progress),
          ),
          SizedBox(
            height: 150,
            child: Align(
              alignment: Alignment(0, 1 - 2 * curve.transform(progress)),
              child: box(30),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Padding(
        padding: .only(right: 54),
        child: Label('time', color: Colors.white54, size: 16),
      ),
    ],
  );
}

class _GraphPainter({
  required final Curve curve,
  required final double progress,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Offset pointAt(double time) =>
        Offset(time * size.width, size.height * (1 - curve.transform(time)));
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = width;

    final graph = Path()..moveTo(0, size.height);
    final done = Path()..moveTo(0, size.height);
    for (var i = 1; i <= 60; i++) {
      final point = pointAt(i / 60);
      graph.lineTo(point.dx, point.dy);
      if (i / 60 <= progress) done.lineTo(point.dx, point.dy);
    }
    final current = pointAt(progress);
    done.lineTo(current.dx, current.dy);

    canvas
      ..drawPath(
        Path()
          ..lineTo(0, size.height)
          ..lineTo(size.width, size.height),
        line(Colors.white38, 2),
      )
      ..drawPath(graph, line(Colors.white24, 3))
      ..drawPath(done, line(brandYellow, 4))
      ..drawCircle(current, 8, Paint()..color = brandYellow);
  }

  @override
  bool shouldRepaint(_GraphPainter oldPainter) =>
      progress != oldPainter.progress;
}

/// Counts how often a widget is built, inside of the builder and as a child.
class const ChildScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: .spaceEvenly,
    children: [
      _column(
        'in the builder',
        PlayAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 2 * pi),
          duration: const Duration(seconds: 3),
          // Not a constant, that is why Flutter builds it again
          builder: (context, value, _) => Transform.rotate(
            angle: value,
            child: _BuildCounter(key: _key),
          ),
        ),
      ),
      _column(
        'as child',
        PlayAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 2 * pi),
          duration: const Duration(seconds: 3),
          builder: (context, value, child) =>
              Transform.rotate(angle: value, child: child),
          child: const _BuildCounter(),
        ),
      ),
    ],
  );

  static final _key = GlobalKey();

  Widget _column(String name, Widget child) => Column(
    mainAxisAlignment: .center,
    children: [
      SizedBox(width: 200, height: 160, child: Center(child: child)),
      const SizedBox(height: 10),
      Label(name),
    ],
  );
}

class const _BuildCounter({super.key}) extends StatefulWidget {
  @override
  State<_BuildCounter> createState() => _BuildCounterState();
}

class _BuildCounterState extends State<_BuildCounter> {
  var _builds = 0;

  @override
  Widget build(BuildContext context) {
    _builds++;
    return Container(
      width: 110,
      height: 110,
      alignment: .center,
      color: squareColor,
      child: Label(
        _builds == 1 ? 'built\n1 time' : 'built\n$_builds times',
        color: brandDark,
      ),
    );
  }
}
