import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
final movie = MovieTween()
  ..scene(duration: const Duration(seconds: 1))
      .tween('size', Tween(begin: 40.0, end: 120.0))
      .tween(
        'color',
        ColorTween(begin: Colors.tealAccent, end: Colors.purpleAccent),
      );
// #end
