import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class SquareWithChild extends StatelessWidget {
  const SquareWithChild({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 2 * pi),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.rotate(angle: value, child: child); // use it here
      },
      child: const FlutterLogo(size: 100), // built only once
    );
    // #end
  }
}
