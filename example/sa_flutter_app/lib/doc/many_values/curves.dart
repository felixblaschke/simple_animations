import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

final movie = MovieTween()
  // #begin
  ..scene(duration: const Duration(seconds: 1), curve: Curves.easeOutBack)
      // #end
      .tween('size', Tween(begin: 40.0, end: 120.0))
      .tween(
        'color',
        ColorTween(begin: Colors.tealAccent, end: Colors.purpleAccent),
      )
      .thenFor(duration: const Duration(seconds: 1), curve: Curves.easeInOut)
      .tween('angle', Tween(begin: 0.0, end: pi));
