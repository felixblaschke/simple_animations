import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
class FinishingSquare extends StatefulWidget {
  const FinishingSquare({super.key});

  @override
  State<FinishingSquare> createState() => _FinishingSquareState();
}

class _FinishingSquareState extends State<FinishingSquare> {
  var isDone = false;

  @override
  Widget build(BuildContext context) {
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 40.0, end: 180.0),
      duration: const Duration(seconds: 2),
      onCompleted: () => setState(() => isDone = true),
      builder: (context, value, child) {
        return Container(
          width: value,
          height: value,
          color: Colors.tealAccent,
          child: isDone ? const Icon(Icons.check, size: 100) : null,
        );
      },
    );
  }
}
// #end
