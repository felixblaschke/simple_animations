import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
final size = MovieTweenProperty<double>();

final movie = MovieTween()
  ..scene(duration: const Duration(seconds: 1))
      .tween(size, Tween(begin: 40.0, end: 120.0));

Widget buildSquare(BuildContext context, Movie value, Widget? child) {
  return Container(
    width: size.from(value), // Dart knows that this is a double
    height: size.from(value),
    color: Colors.tealAccent,
  );
}
// #end
