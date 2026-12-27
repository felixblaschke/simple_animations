import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/doc/playback/tappable_square.dart';
import 'package:simple_animations/simple_animations.dart';

import 'cursor.dart';
import 'scene_kit.dart';

/// Opens and closes the [TappableSquare]. The last tap comes too early.
final tapSteps = [
  for (final at in [1.0, 2.8, 4.6, 5.2]) ...[
    CursorStep(at: at, target: _square, pressed: true),
    CursorStep(at: at + 0.15, target: _square),
  ],
];

Offset _square(WidgetTester tester) =>
    tester.getCenter(find.byType(TappableSquare));

/// Applies every [Control] to an animation that rests in the middle.
class const ControlScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 6);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: 30),
    child: Column(
      mainAxisAlignment: .center,
      children: [
        for (final control in Control.values)
          CustomAnimationBuilder<double>(
            control: control,
            delay: const Duration(seconds: 1),
            startPosition: 0.5,
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 2),
            builder: (context, value, _) =>
                Lane(name: control.name, position: value),
          ),
      ],
    ),
  );
}
