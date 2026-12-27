import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class MovingSquare extends StatelessWidget {
  const MovingSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: -200.0, end: 200.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut, // starts and stops gently
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(value, 0), // moves to the left and right
          child: Container(width: 60, height: 60, color: Colors.tealAccent),
        );
      },
    );
    // #end
  }
}
