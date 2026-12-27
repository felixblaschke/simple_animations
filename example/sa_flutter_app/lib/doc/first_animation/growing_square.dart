import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

void main() => runApp(
  const MaterialApp(
    home: Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: GrowingSquare()),
    ),
  ),
);

class GrowingSquare extends StatelessWidget {
  const GrowingSquare({super.key});

  @override
  Widget build(BuildContext context) {
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 40.0, end: 180.0), // which values?
      duration: const Duration(seconds: 2), // how long?
      builder: (context, value, child) {
        // what does it look like?
        return Container(width: value, height: value, color: Colors.tealAccent);
      },
    );
  }
}
