import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class PulsingSquare extends StatelessWidget {
  const PulsingSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return MirrorAnimationBuilder<double>(
      tween: Tween(begin: 80.0, end: 120.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(width: value, height: value, color: Colors.tealAccent);
      },
    );
    // #end
  }
}
