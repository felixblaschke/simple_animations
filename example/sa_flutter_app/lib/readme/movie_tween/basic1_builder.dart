import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

MovieTween createTween() {
  // #begin
  final tween = MovieTween()
    ..tween(
      'width',
      Tween(begin: 0.0, end: 100.0),
      duration: const Duration(milliseconds: 700),
    )
    ..tween(
      'height',
      Tween(begin: 100.0, end: 200.0),
      duration: const Duration(milliseconds: 700),
    );
  // #end

  return tween;
}
