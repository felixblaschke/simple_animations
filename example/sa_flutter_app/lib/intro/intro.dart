import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import 'intro_effects.dart';
import 'intro_movie.dart';

/// Welcome animation, built with Simple Animations. Tap to skip it.
class Intro extends StatefulWidget {
  const Intro({required this.onLeave, required this.onGone, super.key});

  /// Called when the intro starts to disappear.
  final VoidCallback onLeave;

  /// Called when the intro is no longer visible.
  final VoidCallback onGone;

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  static const _words = ['simple', 'animations'];

  final _movie = IntroMovie(letterCount: _words.join().length);
  var _isLeaving = false;

  void _leave() {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    widget.onLeave();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _leave,
      child: Semantics(
        label: 'simple animations Example App',
        excludeSemantics: true,
        // Fly through the title when leaving
        child: CustomAnimationBuilder<double>(
          control: _isLeaving ? Control.play : Control.stop,
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 650),
          onCompleted: widget.onGone,
          builder: (context, value, child) => Opacity(
            opacity: 1 - Curves.easeIn.transform(value),
            child: Transform.scale(
              scale: 1 + 7 * Curves.easeInCubic.transform(value),
              child: child,
            ),
          ),
          child: PlayAnimationBuilder<Movie>(
            tween: _movie.tween,
            duration: _movie.tween.duration,
            onCompleted: _leave,
            builder: (context, movie, _) => _buildFrame(context, movie),
          ),
        ),
      ),
    );
  }

  Widget _buildFrame(BuildContext context, Movie movie) {
    final clock = _movie.clock.from(movie);
    final shake = _movie.shake.from(movie);
    // The shake value is also set before the bang
    final amplitude = _movie.charge.from(movie) < 1 ? 0.0 : 26 * shake * shake;

    return Material(
      color: brandDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Transform.translate(
            offset: Offset(
              sin(clock * 71) * amplitude,
              cos(clock * 93) * amplitude,
            ),
            child: Transform.rotate(
              angle: sin(clock * 57) * amplitude * 0.0015,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: IntroEffectsPainter(
                      charge: _movie.charge.from(movie),
                      shockwave: _movie.shockwave.from(movie),
                      explosion: _movie.explosion.from(movie),
                    ),
                  ),
                  Transform.scale(
                    // slowly move closer all the time
                    scale: _movie.zoom.from(movie) + clock * 0.02,
                    child: _buildTitle(context, movie),
                  ),
                ],
              ),
            ),
          ),
          if (_movie.charge.from(movie) == 1)
            ColoredBox(
              color: Colors.white.withValues(alpha: _movie.flash.from(movie)),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, Movie movie) {
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Shine(
              progress: _movie.shine.from(movie),
              child: Flex(
                direction: isPortrait ? Axis.vertical : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                spacing: isPortrait ? 0 : 28,
                children: [
                  _buildWord(_words[0], movie, firstLetter: 0),
                  _buildWord(_words[1], movie, firstLetter: _words[0].length),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildBadge(movie),
          ],
        ),
      ),
    );
  }

  Widget _buildWord(String word, Movie movie, {required int firstLetter}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, char) in word.split('').indexed)
          _buildLetter(char, _movie.letters[firstLetter + i], movie),
      ],
    );
  }

  Widget _buildLetter(String char, LetterProperties letter, Movie movie) {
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
              fontWeight: FontWeight.w900,
              color: letter.color
                  .from(movie)!
                  .withValues(alpha: letter.opacity.from(movie)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(Movie movie) {
    return CustomPaint(
      painter: ConfettiPainter(progress: _movie.confetti.from(movie)),
      child: Opacity(
        opacity: _movie.badgeOpacity.from(movie),
        child: Transform.rotate(
          angle: -0.05,
          child: Transform.scale(
            scale: _movie.badgeScale.from(movie),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
              decoration: BoxDecoration(
                color: brandColors[2],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Example App',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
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
class _Shine extends StatelessWidget {
  const _Shine({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress == 0 || progress == 1) return child;

    final center = -2.0 + 4 * progress;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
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
