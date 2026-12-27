import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'lane.dart';

/// The same movement, played by three different widgets.
class BuildersDemo extends StatelessWidget {
  const BuildersDemo({required this.duration, this.fps, super.key});

  final Duration duration;
  final int? fps; // limits the frame rate, null means as smooth as possible

  static final tween = Tween(begin: -1.0, end: 1.0);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Lane(
          label: 'Play',
          child: PlayAnimationBuilder<double>(
            tween: tween,
            duration: duration,
            fps: fps,
            builder: roll,
            child: const RollingSquare(),
          ),
        ),
        Lane(
          label: 'Loop',
          child: LoopAnimationBuilder<double>(
            tween: tween,
            duration: duration,
            fps: fps,
            builder: roll,
            child: const RollingSquare(),
          ),
        ),
        Lane(
          label: 'Mirror',
          child: MirrorAnimationBuilder<double>(
            tween: tween,
            duration: duration,
            fps: fps,
            builder: roll,
            child: const RollingSquare(),
          ),
        ),
      ],
    );
  }

  /// Called for every frame with the current value of the tween.
  Widget roll(BuildContext context, double value, Widget? child) {
    return Align(
      alignment: Alignment(value, 1),
      child: Transform.rotate(angle: value * pi, child: child),
    );
  }
}
