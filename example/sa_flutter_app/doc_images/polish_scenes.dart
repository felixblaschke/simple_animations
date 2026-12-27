import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/doc/polish/score.dart';
import 'package:simple_animations/simple_animations.dart';

import 'scene_kit.dart';

/// Replaces the content of an animation: with and without a key.
class const KeyScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 6);

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) {
      final points = 1 + time ~/ 1.5;
      return PairScene(
        left: ('without key', _scoreWithoutKey(points)),
        right: ('with key', Score(points: points)),
      );
    },
  );

  Widget _scoreWithoutKey(int points) => PlayAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOutBack,
    builder: (context, value, child) =>
        Transform.scale(scale: value, child: child),
    child: Text(
      '$points',
      style: const TextStyle(fontSize: 100, color: Colors.tealAccent),
    ),
  );
}

/// Turns two squares: one of them with a limited frame rate.
///
/// The limit depends on the real time, but the time of the images is simulated.
/// That is why this scene skips the frames on its own.
class const FrameRateScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) => PairScene(
      left: ('no limit', _turned(time)),
      right: ('fps: 5', _turned((time * 5).floor() / 5)),
    ),
  );

  Widget _turned(double time) =>
      Transform.rotate(angle: time / 4 * 2 * pi, child: box(100));
}
