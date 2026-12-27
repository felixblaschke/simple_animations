import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class TurningSquare extends StatelessWidget {
  const TurningSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: pi / 2), // a quarter turn
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value, // the value is an angle now
          child: Container(width: 100, height: 100, color: Colors.tealAccent),
        );
      },
    );
    // #end
  }
}
