import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class JumpingSquare extends StatefulWidget {
  const JumpingSquare({super.key});

  @override
  State<JumpingSquare> createState() => _JumpingSquareState();
}

// #begin
class _JumpingSquareState extends State<JumpingSquare> with AnimationMixin {
  late final breath = createController();
  late final jump = createController();

  late final size = Tween(begin: 80.0, end: 100.0).animate(breath);
  late final height = Tween(begin: 0.0, end: 70.0)
      .chain(CurveTween(curve: Curves.easeOut)) // slows down at the top
      .animate(jump);

  @override
  void initState() {
    super.initState();
    breath.mirror(duration: const Duration(seconds: 1));
  }

  Future<void> _jump() async {
    await jump.play(duration: const Duration(milliseconds: 300)); // up
    await jump.playReverse(); // and down again
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, -height.value),
      child: GestureDetector(
        onTap: _jump,
        child: Container(
          width: size.value,
          height: size.value,
          color: Colors.tealAccent,
        ),
      ),
    );
  }
}
// #end
