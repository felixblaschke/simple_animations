import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'record.dart';

/// A record that plays the way [control] tells it to.
class ControlDemo extends StatelessWidget {
  const ControlDemo({required this.control, super.key});

  final Control control;

  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      control: control, // change this value to control the animation
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 4),
      builder: (context, value, child) {
        return RecordProgress(
          progress: value,
          child: Transform.rotate(
            angle: value * 2 * pi * 2, // two turns
            child: child,
          ),
        );
      },
      child: const Record(), // built only once
    );
  }
}
