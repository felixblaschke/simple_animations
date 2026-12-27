import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class DebuggedSquare extends StatelessWidget {
  const DebuggedSquare({super.key});

  @override
  Widget build(BuildContext context) {
    // #begin
    return AnimationDeveloperTools(
      position: AnimationDeveloperToolsPosition.bottom,
      child: Center(
        child: PlayAnimationBuilder<double>(
          developerMode: true, // connects the animation to the toolbar
          tween: Tween(begin: 40.0, end: 140.0),
          duration: const Duration(seconds: 2),
          builder: (context, value, child) {
            return Container(
              width: value,
              height: value,
              color: Colors.tealAccent,
            );
          },
        ),
      ),
    );
    // #end
  }
}
