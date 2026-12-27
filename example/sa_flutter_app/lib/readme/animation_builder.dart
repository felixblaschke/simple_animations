import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class SpinningSquare extends StatelessWidget {
  const SpinningSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return LoopAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 2 * pi), // one full turn
      duration: const Duration(seconds: 1),
      builder: (context, value, child) {
        return Transform.rotate(angle: value, child: child);
      },
      child: const FlutterLogo(),
    );
    // #end
  }
}
