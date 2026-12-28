import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';

/// The words of the title.
const introWords = ['Simple', 'Animations'];

/// The screenplay of the intro: one [MovieTween] that keeps all effects in sync.
///
///  * charge: squares get sucked into a glowing core
///  * bang: the core explodes and the letters slam in, one after another
///  * badge: the subtitle drops and sends a wave through the letters
class IntroMovie {
  IntroMovie() {
    final random = Random(7);
    final letterCount = introWords.join().length;

    tween
      ..tween(clock, Tween(begin: 0.0, end: _end / 1000), duration: _ms(_end))
      // charge
      ..tween(charge, Tween(begin: 0.0, end: 1.0), duration: _ms(_bang))
      // bang
      ..scene(
        begin: _ms(_bang),
        duration: _ms(500),
      ).tween(flash, Tween(begin: 0.9, end: 0.0), curve: Curves.easeOut)
      ..scene(
        begin: _ms(_bang),
        duration: _ms(900),
      ).tween(shake, Tween(begin: 1.0, end: 0.0), curve: Curves.easeOut)
      ..scene(
        begin: _ms(_bang),
        duration: _ms(700),
      ).tween(zoom, Tween(begin: 1.5, end: 1.0), curve: Curves.easeOutCubic)
      // badge
      ..scene(begin: _ms(_badge - 180), duration: _ms(180))
          .tween(badgeScale, Tween(begin: 7.0, end: 0.8), curve: Curves.easeIn)
          .tween(badgeOpacity, Tween(begin: 0.0, end: 1.0))
          .thenTween(
            badgeScale,
            Tween(begin: 0.8, end: 1.0),
            duration: _ms(900),
            curve: Curves.elasticOut,
          )
      ..scene(
        begin: _ms(_badge),
        duration: _ms(500),
      ).tween(shake, Tween(begin: 0.6, end: 0.0), curve: Curves.easeOut)
      ..scene(
        begin: _ms(_badge + 100),
        duration: _ms(1000),
      ).tween(shine, Tween(begin: 0.0, end: 1.0), curve: Curves.easeInOut);

    _addBurst(
      explosion,
      begin: _bang,
      duration: 2600,
      travelCurve: Curves.easeOutExpo,
    );
    _addBurst(
      confetti,
      begin: _badge,
      duration: 1500,
      travelCurve: Curves.easeOut,
    );

    // One shockwave follows the other, but all fade out at the same time
    for (final (i, shockwave) in shockwaves.indexed) {
      tween
          .scene(begin: _ms(_bang + i * 150), end: _ms(_bang + 1300))
          .tween(
            shockwave.radius,
            Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOutCubic,
          )
          .tween(shockwave.opacity, Tween(begin: 1.0, end: 0.0));
    }

    for (var i = 0; i < letterCount; i++) {
      final letter = LetterProperties();
      letters.add(letter);

      final direction = random.nextDouble() * 2 * pi;
      final spin = (random.nextDouble() - 0.5) * 5;

      tween
        ..scene(begin: _ms(_bang + 60 + i * 65), duration: _ms(260))
            .tween(letter.opacity, Tween(begin: 0.0, end: 1.0))
            .tween(
              letter.offset,
              Tween(
                begin: Offset.fromDirection(direction, 420),
                end: Offset.zero,
              ),
              curve: Curves.easeIn,
            )
            .tween(
              letter.rotation,
              Tween(begin: spin, end: -spin / 12),
              curve: Curves.easeIn,
            )
            .tween(
              letter.scale,
              Tween(begin: 7.0, end: 0.65),
              curve: Curves.easeIn,
            )
            .thenFor(duration: _ms(800), curve: Curves.elasticOut)
            .tween(letter.scale, Tween(begin: 0.65, end: 1.0))
            .tween(letter.rotation, Tween(begin: -spin / 12, end: 0.0))
            .tween(
              letter.color,
              ColorTween(
                begin: brandColors[i % brandColors.length],
                end: Colors.white,
              ),
              curve: Curves.easeIn,
            )
        ..scene(begin: _ms(_badge + i * 35), duration: _ms(160))
            .tween(
              letter.hop,
              Tween(begin: 0.0, end: -26.0),
              curve: Curves.easeOut,
            )
            .thenTween(
              letter.hop,
              Tween(begin: -26.0, end: 0.0),
              duration: _ms(600),
              curve: Curves.bounceOut,
            );
    }
  }

  void _addBurst(
    BurstProperties burst, {
    required int begin,
    required int duration,
    required Curve travelCurve,
  }) {
    tween
        .scene(begin: _ms(begin), duration: _ms(duration))
        .tween(burst.time, Tween(begin: 0.0, end: 1.0))
        .tween(burst.travel, Tween(begin: 0.0, end: 1.0), curve: travelCurve)
        .tween(burst.turn, Tween(begin: 0.0, end: 1.0), curve: Curves.easeOut)
        .tween(
          burst.opacity,
          Tween(begin: 1.0, end: 0.0),
          curve: Curves.easeInQuad,
        );
  }

  static const _bang = 1000;
  static const _badge = 2750;
  static const _end = 4500;

  static Duration _ms(int milliseconds) => Duration(milliseconds: milliseconds);

  final tween = MovieTween();

  final clock = MovieTweenProperty<double>();
  final charge = MovieTweenProperty<double>();
  final flash = MovieTweenProperty<double>();
  final shockwaves = [for (var i = 0; i < 3; i++) ShockwaveProperties()];
  final explosion = BurstProperties();
  final shake = MovieTweenProperty<double>();
  final zoom = MovieTweenProperty<double>();
  final badgeScale = MovieTweenProperty<double>();
  final badgeOpacity = MovieTweenProperty<double>();
  final confetti = BurstProperties();
  final shine = MovieTweenProperty<double>();
  final letters = <LetterProperties>[];
}

/// The animated properties of a ring that spreads out.
class ShockwaveProperties {
  final radius = MovieTweenProperty<double>();
  final opacity = MovieTweenProperty<double>();
}

/// The animated properties of many squares that fly apart.
class BurstProperties {
  /// Passes evenly. Gravity depends on it.
  final time = MovieTweenProperty<double>();

  /// How far the squares are away from the center.
  final travel = MovieTweenProperty<double>();
  final turn = MovieTweenProperty<double>();
  final opacity = MovieTweenProperty<double>();
}

/// The animated properties of a single letter.
class LetterProperties {
  final opacity = MovieTweenProperty<double>();
  final offset = MovieTweenProperty<Offset>();
  final rotation = MovieTweenProperty<double>();
  final scale = MovieTweenProperty<double>();
  final color = MovieTweenProperty<Color?>();
  final hop = MovieTweenProperty<double>();
}
