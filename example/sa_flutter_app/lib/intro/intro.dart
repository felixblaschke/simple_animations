import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'intro_movie.dart';
import 'intro_scene.dart';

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
  final _movie = IntroMovie();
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
            builder: (context, movie, _) =>
                IntroScene(script: _movie, movie: movie),
          ),
        ),
      ),
    );
  }
}
