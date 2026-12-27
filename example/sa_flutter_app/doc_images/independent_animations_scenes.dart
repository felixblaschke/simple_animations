import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';
import 'package:sa_flutter_app/doc/independent_animations/jumping_square.dart';
import 'package:simple_animations/simple_animations.dart';

import 'cursor.dart';
import 'scene_kit.dart';

/// Taps the [JumpingSquare] twice.
final jumpSteps = [
  for (final at in [1.0, 2.6]) ...[
    CursorStep(at: at, target: _square, pressed: true),
    CursorStep(at: at + 0.12, target: _square),
  ],
];

Offset _square(WidgetTester tester) =>
    tester.getCenter(find.byType(JumpingSquare)) + const Offset(20, 25);

/// Shows how a tween turns the value of a controller into a size.
class const ControllerScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => MirrorAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(seconds: 2),
    builder: (context, value, _) {
      final size = Tween(begin: 80.0, end: 120.0).transform(value);
      return Row(
        mainAxisAlignment: .spaceEvenly,
        children: [
          _step('controller', value.toStringAsFixed(2), brandYellow),
          const Icon(Icons.arrow_forward, size: 36, color: Colors.white54),
          _step('size', '${size.round()}', squareColor),
          const Icon(Icons.arrow_forward, size: 36, color: Colors.white54),
          SizedBox(width: 130, child: Center(child: box(size))),
        ],
      );
    },
  );

  Widget _step(String name, String value, Color color) => SizedBox(
    width: 120,
    child: Column(
      mainAxisAlignment: .center,
      children: [
        Label(name),
        const SizedBox(height: 10),
        Label(value, color: color, size: 40),
      ],
    ),
  );
}

/// Shows two controllers next to the square that uses both of them.
class const RhythmScene({super.key}) extends StatefulWidget {
  static const length = Duration(seconds: 10);

  @override
  State<RhythmScene> createState() => _RhythmSceneState();
}

class _RhythmSceneState extends State<RhythmScene> with AnimationMixin {
  late final breath = createController();
  late final turn = createController();

  @override
  void initState() {
    super.initState();
    breath.mirror(duration: const Duration(seconds: 1));
    turn.loop(duration: const Duration(seconds: 5));
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: .spaceEvenly,
    children: [
      SizedBox(
        width: 370,
        child: Column(
          mainAxisAlignment: .center,
          spacing: 20,
          children: [
            Lane(name: 'breath.mirror', position: breath.value),
            Lane(name: 'turn.loop', position: turn.value, color: brandOrange),
          ],
        ),
      ),
      SizedBox(
        width: 180,
        child: Center(
          child: Transform.rotate(
            angle: turn.value * 2 * pi,
            child: box(80 + 40 * breath.value),
          ),
        ),
      ),
    ],
  );
}
