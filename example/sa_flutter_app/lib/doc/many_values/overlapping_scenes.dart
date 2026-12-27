import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

final movie = MovieTween()
  ..scene(duration: const Duration(seconds: 1))
      .tween('size', Tween(begin: 40.0, end: 120.0))
      .tween(
        'color',
        ColorTween(begin: Colors.tealAccent, end: Colors.purpleAccent),
      )
      // #begin
      .thenFor(
        delay: const Duration(milliseconds: -500), // half a second earlier
        duration: const Duration(seconds: 1),
      )
      // #end
      .tween('angle', Tween(begin: 0.0, end: pi));
