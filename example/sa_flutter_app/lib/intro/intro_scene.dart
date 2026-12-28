import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import 'intro_effects.dart';
import 'intro_movie.dart';

/// Shows a single moment of the intro.
class const IntroScene({
  required final IntroMovie script,
  required final Movie movie,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final clock = script.clock.from(movie);
    final shake = script.shake.from(movie);
    // The shake value is also set before the bang
    final amplitude = script.charge.from(movie) < 1 ? 0.0 : 26 * shake * shake;

    return Material(
      color: brandDark,
      child: Stack(
        fit: .expand,
        children: [
          Transform.translate(
            offset: Offset(
              sin(clock * 71) * amplitude,
              cos(clock * 93) * amplitude,
            ),
            child: Transform.rotate(
              angle: sin(clock * 57) * amplitude * 0.0015,
              child: Stack(
                fit: .expand,
                children: [
                  CustomPaint(
                    painter: IntroEffectsPainter(
                      charge: script.charge.from(movie),
                      shockwaves: [
                        for (final shockwave in script.shockwaves)
                          (
                            radius: shockwave.radius.from(movie),
                            opacity: shockwave.opacity.from(movie),
                          ),
                      ],
                      explosion: _burst(script.explosion),
                    ),
                  ),
                  Transform.scale(
                    // slowly move closer all the time
                    scale: script.zoom.from(movie) + clock * 0.02,
                    child: LayoutBuilder(builder: _buildTitle),
                  ),
                ],
              ),
            ),
          ),
          if (script.charge.from(movie) == 1)
            ColoredBox(
              color: Colors.white.withValues(alpha: script.flash.from(movie)),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, BoxConstraints constraints) {
    final isPortrait = constraints.maxHeight > constraints.maxWidth;

    return Padding(
      padding: const .symmetric(horizontal: 48),
      child: FittedBox(
        fit: .scaleDown,
        child: Column(
          mainAxisSize: .min,
          children: [
            _Shine(
              progress: script.shine.from(movie),
              child: Flex(
                direction: isPortrait ? .vertical : .horizontal,
                mainAxisSize: .min,
                spacing: isPortrait ? 0 : 28,
                children: [
                  _buildWord(introWords[0], firstLetter: 0),
                  _buildWord(introWords[1], firstLetter: introWords[0].length),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildWord(String word, {required int firstLetter}) {
    return Row(
      mainAxisSize: .min,
      children: [
        for (final (i, char) in word.split('').indexed)
          _buildLetter(char, script.letters[firstLetter + i]),
      ],
    );
  }

  Widget _buildLetter(String char, LetterProperties letter) {
    return Transform.translate(
      offset: letter.offset.from(movie) + Offset(0, letter.hop.from(movie)),
      child: Transform.rotate(
        angle: letter.rotation.from(movie),
        child: Transform.scale(
          scale: letter.scale.from(movie),
          child: Text(
            char,
            style: TextStyle(
              fontSize: 104,
              height: 1.1,
              fontWeight: .w900,
              color: letter.color
                  .from(movie)!
                  .withValues(alpha: letter.opacity.from(movie)),
            ),
          ),
        ),
      ),
    );
  }

  Burst _burst(BurstProperties properties) => (
    time: properties.time.from(movie),
    travel: properties.travel.from(movie),
    turn: properties.turn.from(movie),
    opacity: properties.opacity.from(movie),
  );

  Widget _buildBadge() {
    return CustomPaint(
      painter: ConfettiPainter(_burst(script.confetti)),
      child: Opacity(
        opacity: script.badgeOpacity.from(movie),
        child: Transform.rotate(
          angle: -0.05,
          child: Transform.scale(
            scale: script.badgeScale.from(movie),
            child: Container(
              padding: const .symmetric(horizontal: 32, vertical: 10),
              decoration: BoxDecoration(
                color: brandColors[2],
                borderRadius: .circular(12),
              ),
              child: const Text(
                'Example App',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: .w800,
                  color: brandDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves a colorful band of light over its [child].
class const _Shine({
  required final double progress,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (progress == 0 || progress == 1) return child;

    final center = -2.0 + 4 * progress;
    return ShaderMask(
      blendMode: .srcATop,
      shaderCallback: LinearGradient(
        begin: Alignment(center - 0.7, -0.3),
        end: Alignment(center + 0.7, 0.3),
        colors: [
          brandColors[0].withValues(alpha: 0),
          ...brandColors,
          brandColors.last.withValues(alpha: 0),
        ],
      ).createShader,
      child: child,
    );
  }
}
