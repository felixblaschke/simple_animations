import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class Score extends StatelessWidget {
  const Score({required this.points, super.key});

  final int points;

  @override
  Widget build(BuildContext context) {
    // #begin
    return PlayAnimationBuilder<double>(
      key: ValueKey(points), // new points are a new animation
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Text(
        '$points',
        style: const TextStyle(fontSize: 100, color: Colors.tealAccent),
      ),
    );
    // #end
  }
}
