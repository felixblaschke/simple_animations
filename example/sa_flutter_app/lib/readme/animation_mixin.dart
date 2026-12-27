import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class Creature extends StatefulWidget {
  const Creature({super.key});

  @override
  State<Creature> createState() => _CreatureState();
}

// #begin
class _CreatureState extends State<Creature> with AnimationMixin {
  late final breath = createController();
  late final blink = createController();

  @override
  void initState() {
    super.initState();
    breath.mirror(duration: const Duration(milliseconds: 1600));
    blink.loop(duration: const Duration(milliseconds: 2300));
  }

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 1 + breath.value * 0.1,
      child: Opacity(opacity: 1 - blink.value, child: const FlutterLogo()),
    );
  }
}
// #end
