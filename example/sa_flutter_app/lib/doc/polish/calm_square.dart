import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class CalmSquare extends StatelessWidget {
  const CalmSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return LoopAnimationBuilder<double>(
      fps: 5, // at most 5 pictures per second
      tween: Tween(begin: 0.0, end: 2 * pi),
      duration: const Duration(seconds: 4),
      builder: (context, value, child) {
        return Transform.rotate(angle: value, child: child);
      },
      child: Container(width: 100, height: 100, color: Colors.tealAccent),
    );
    // #end
  }
}
