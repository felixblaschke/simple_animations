import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'rocket_scene.dart';
import 'timeline.dart';

/// The script: which property changes when?
class RocketScript {
  final tween = MovieTween();

  final flame = MovieTweenProperty<double>();
  final shake = MovieTweenProperty<double>();
  final smokeSpread = MovieTweenProperty<double>();
  final smokeOpacity = MovieTweenProperty<double>();
  final altitude = MovieTweenProperty<double>();
  final rotation = MovieTweenProperty<double>();
  final sky = MovieTweenProperty<Color?>();
  final stars = MovieTweenProperty<double>();

  late final Map<String, MovieScene> scenes;

  RocketScript() {
    // A scene has a time span and animates any number of properties
    final ignition = tween
        .scene(begin: _ms(0), end: _ms(1200))
        .tween(flame, Tween(begin: 0.0, end: 1.0))
        .tween(shake, Tween(begin: 0.0, end: 1.0))
        .tween(
          smokeSpread,
          Tween(begin: 0.0, end: 1.0),
          curve: Curves.easeOut,
          shiftEnd: _ms(500),
        )
        .tween(smokeOpacity, Tween(begin: 0.9, end: 0.0), shiftEnd: _ms(500));

    // Scenes can be chained
    final liftoff = ignition
        .thenFor(duration: _ms(2000), curve: Curves.easeInOutCubic)
        .tween(altitude, Tween(begin: 0.0, end: 1.0))
        .tween(shake, Tween(begin: 1.0, end: 0.0))
        .tween(sky, ColorTween(begin: daySky, end: nightSky))
        .tween(stars, Tween(begin: 0.0, end: 1.0), shiftBegin: _ms(800));

    final flip = liftoff
        .thenFor(duration: _ms(1300), delay: _ms(100))
        .tween(
          rotation,
          Tween(begin: 0.0, end: 2 * pi),
          curve: Curves.easeInOutBack,
        );

    // Properties can start later or end later than their scene
    final landing = flip
        .thenFor(duration: _ms(2300), delay: _ms(100))
        .tween(
          altitude,
          Tween(begin: 1.0, end: 0.0),
          curve: Curves.easeInOutCubic,
        )
        .tween(sky, ColorTween(begin: nightSky, end: daySky))
        .tween(stars, Tween(begin: 1.0, end: 0.0), shiftEnd: _ms(-900))
        .tween(flame, Tween(begin: 1.0, end: 0.0), shiftBegin: _ms(2000))
        .tween(
          smokeSpread,
          Tween(begin: 0.0, end: 1.0),
          curve: Curves.easeOut,
          shiftBegin: _ms(1800),
          shiftEnd: _ms(500),
        )
        .tween(
          smokeOpacity,
          Tween(begin: 0.9, end: 0.0),
          shiftBegin: _ms(1800),
          shiftEnd: _ms(500),
        );

    scenes = {
      'ignition': ignition,
      'liftoff': liftoff,
      'flip': flip,
      'landing': landing,
    };
  }

  static Duration _ms(int milliseconds) => Duration(milliseconds: milliseconds);
}

/// Plays the script and allows to seek in it.
class RocketDemo extends StatefulWidget {
  const RocketDemo({super.key});

  @override
  State<RocketDemo> createState() => _RocketDemoState();
}

class _RocketDemoState extends State<RocketDemo> with AnimationMixin {
  final script = RocketScript();
  late final Animation<Movie> animation;

  @override
  void initState() {
    animation = script.tween.animate(controller);
    controller.loop(duration: script.tween.duration);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final movie = animation.value;

    return Column(
      spacing: 16,
      children: [
        Expanded(
          child: RocketScene(
            time: controller.value,
            flame: script.flame.from(movie),
            shake: script.shake.from(movie),
            smokeSpread: script.smokeSpread.from(movie),
            smokeOpacity: script.smokeOpacity.from(movie),
            altitude: script.altitude.from(movie),
            rotation: script.rotation.from(movie),
            sky: script.sky.from(movie)!,
            stars: script.stars.from(movie),
          ),
        ),
        Timeline(
          scenes: script.scenes,
          duration: script.tween.duration,
          position: controller.value,
          onSeek: (position) => controller.value = position,
          onSeekEnd: () => controller.loop(),
        ),
      ],
    );
  }
}
