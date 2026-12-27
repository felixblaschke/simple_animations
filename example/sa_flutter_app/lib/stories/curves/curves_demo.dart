import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'elevator.dart';

/// A swarm of squares. All of them move the same way, but start one after
/// another.
class CurvesDemo extends StatelessWidget {
  const CurvesDemo({required this.curve, required this.delay, super.key});

  final Curve curve;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 9; i++)
          Expanded(
            child: CustomAnimationBuilder<double>(
              control: Control.mirror,
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1400),
              curve: curve, // changes the character of the movement
              delay: delay * i, // every square waits a bit longer
              builder: (context, value, child) {
                return Elevator(height: value, child: child!);
              },
              child: ElevatorCar(index: i),
            ),
          ),
      ],
    );
  }
}
