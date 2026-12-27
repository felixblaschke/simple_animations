// #begin
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class BreathingSquare extends StatefulWidget {
  const BreathingSquare({super.key});

  @override
  State<BreathingSquare> createState() => _BreathingSquareState();
}

class _BreathingSquareState extends State<BreathingSquare> with AnimationMixin {
  // the controller runs from 0 to 1, the tween turns that into a size
  late final size = Tween(begin: 80.0, end: 120.0).animate(controller);

  @override
  void initState() {
    super.initState();
    controller.mirror(duration: const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.value,
      height: size.value,
      color: Colors.tealAccent,
    );
  }
}
// #end
