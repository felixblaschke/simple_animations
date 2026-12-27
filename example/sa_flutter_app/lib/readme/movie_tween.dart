import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
final flight = MovieTween()
  // Lift off: rise while the sky gets dark ...
  ..scene(duration: const Duration(seconds: 2))
      .tween('altitude', Tween(begin: 0.0, end: 300.0))
      .tween('sky', ColorTween(begin: Colors.blue, end: Colors.black))
      // ... then do a flip
      .thenFor(duration: const Duration(seconds: 1))
      .tween('rotation', Tween(begin: 0.0, end: 2 * pi));
// #end
