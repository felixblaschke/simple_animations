import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'intro_movie.dart';
import 'intro_scene.dart';

/// Welcome animation, built with Simple Animations. Tap to skip it.
class const Intro({
  /// Called when the intro starts to disappear.
  required final VoidCallback onLeave,

  /// Called when the intro is no longer visible.
  required final VoidCallback onGone,
  super.key,
}) extends StatefulWidget {
  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  final _movie = IntroMovie();

  /// Flies through the title while it fades out.
  static final _exit = MovieTween()
    ..scene(duration: const Duration(milliseconds: 650))
        .tween('opacity', Tween(begin: 1.0, end: 0.0), curve: Curves.easeIn)
        .tween('scale', Tween(begin: 1.0, end: 8.0), curve: Curves.easeInCubic);

  var _isLeaving = false;

  void _leave() {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    widget.onLeave();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: .opaque,
      onTap: _leave,
      child: Semantics(
        label: 'Simple Animations Example App',
        excludeSemantics: true,
        child: CustomAnimationBuilder<Movie>(
          control: _isLeaving ? .play : .stop,
          tween: _exit,
          duration: _exit.duration,
          onCompleted: widget.onGone,
          builder: (context, exit, child) => Opacity(
            opacity: exit.get('opacity'),
            child: Transform.scale(scale: exit.get('scale'), child: child),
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
