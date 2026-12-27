import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class StaggeredSquares extends StatelessWidget {
  const StaggeredSquares({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 5; i++)
          PlayAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 80.0),
            duration: const Duration(milliseconds: 600),
            delay: Duration(milliseconds: 150 * i), // each one waits longer
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Container(
                margin: const EdgeInsets.all(8),
                width: 80,
                height: value,
                color: Colors.tealAccent,
              );
            },
          ),
      ],
    );
    // #end
  }
}
