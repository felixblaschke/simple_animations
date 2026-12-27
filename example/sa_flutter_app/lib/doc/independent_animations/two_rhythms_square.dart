import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class TwoRhythmsSquare extends StatefulWidget {
  const TwoRhythmsSquare({super.key});

  @override
  State<TwoRhythmsSquare> createState() => _TwoRhythmsSquareState();
}

// #begin
class _TwoRhythmsSquareState extends State<TwoRhythmsSquare>
    with AnimationMixin {
  late final breath = createController();
  late final turn = createController();

  late final size = Tween(begin: 80.0, end: 120.0).animate(breath);
  late final angle = Tween(begin: 0.0, end: 2 * pi).animate(turn);

  @override
  void initState() {
    super.initState();
    breath.mirror(duration: const Duration(seconds: 1));
    turn.loop(duration: const Duration(seconds: 5));
  }

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle.value,
      child: Container(
        width: size.value,
        height: size.value,
        color: Colors.tealAccent,
      ),
    );
  }
}
// #end
