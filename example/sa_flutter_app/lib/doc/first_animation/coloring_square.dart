import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class ColoringSquare extends StatelessWidget {
  const ColoringSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return PlayAnimationBuilder<Color?>(
      tween: ColorTween(begin: Colors.tealAccent, end: Colors.purpleAccent),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Container(width: 100, height: 100, color: value);
      },
    );
    // #end
  }
}
