import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class HalfWaySquare extends StatelessWidget {
  const HalfWaySquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return CustomAnimationBuilder<double>(
      startPosition: 0.5, // 0.0 is the beginning and 1.0 is the end
      tween: Tween(begin: 40.0, end: 180.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Container(width: value, height: value, color: Colors.tealAccent);
      },
    );
    // #end
  }
}
