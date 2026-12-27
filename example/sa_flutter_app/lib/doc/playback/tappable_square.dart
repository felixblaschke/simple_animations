import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

// #begin
class TappableSquare extends StatefulWidget {
  const TappableSquare({super.key});

  @override
  State<TappableSquare> createState() => _TappableSquareState();
}

class _TappableSquareState extends State<TappableSquare> {
  var isOpen = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => isOpen = !isOpen),
      child: CustomAnimationBuilder<double>(
        control: isOpen ? Control.play : Control.playReverse,
        tween: Tween(begin: 60.0, end: 180.0),
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          return Container(
            width: value,
            height: value,
            color: Colors.tealAccent,
          );
        },
      ),
    );
  }
}
// #end
