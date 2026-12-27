import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

class DebuggedMixinSquare extends StatefulWidget {
  const DebuggedMixinSquare({super.key});

  @override
  State<DebuggedMixinSquare> createState() => _DebuggedMixinSquareState();
}

class _DebuggedMixinSquareState extends State<DebuggedMixinSquare>
    with AnimationMixin {
  // #begin
  @override
  void initState() {
    super.initState();
    enableDeveloperMode(controller); // connects it to the toolbar
  }
  // #end

  @override
  Widget build(BuildContext context) => Container(
    width: 100 * controller.value,
    height: 100 * controller.value,
    color: Colors.tealAccent,
  );
}
