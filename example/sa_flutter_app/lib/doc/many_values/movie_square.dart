import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
class MovieSquare extends StatelessWidget {
  const MovieSquare({super.key});

  // Create it once, not again for every build
  static final movie = MovieTween()
    ..scene(duration: const Duration(seconds: 1))
        .tween('size', Tween(begin: 40.0, end: 120.0))
        .tween(
          'color',
          ColorTween(begin: Colors.tealAccent, end: Colors.purpleAccent),
        )
        .thenFor(duration: const Duration(seconds: 1))
        .tween('angle', Tween(begin: 0.0, end: pi));

  @override
  Widget build(BuildContext context) {
    return PlayAnimationBuilder<Movie>(
      tween: movie,
      duration: movie.duration, // as long as all scenes together
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value.get('angle'),
          child: Container(
            width: value.get('size'),
            height: value.get('size'),
            color: value.get('color'),
          ),
        );
      },
    );
  }
}
// #end
