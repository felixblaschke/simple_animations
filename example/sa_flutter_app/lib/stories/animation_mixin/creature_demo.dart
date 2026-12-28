import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'creature.dart';

/// A creature that breathes, blinks, sways and jumps, all at the same time.
class CreatureDemo extends StatefulWidget {
  const CreatureDemo({
    required this.breathes,
    required this.blinks,
    required this.sways,
    super.key,
  });

  final bool breathes;
  final bool blinks;
  final bool sways;

  @override
  State<CreatureDemo> createState() => _CreatureDemoState();
}

// The mixin creates and disposes the controllers and rebuilds the widget
class _CreatureDemoState extends State<CreatureDemo> with AnimationMixin {
  late final breath = createController();
  late final blink = createController();
  late final sway = createController();
  late final jump = createController();

  late final size = Tween(
    begin: 1.0,
    end: 1.12,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(breath);
  late final tilt = Tween(
    begin: 0.0,
    end: 1.0,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(sway);
  late final blinkMovie = blinking.animate(blink);
  late final jumpMovie = jumping.animate(jump);

  // Keeps the eyes open until the first scene begins
  static final blinking = MovieTween()
    ..scene(
          begin: const Duration(milliseconds: 2100),
          duration: const Duration(milliseconds: 100),
        )
        .tween('eyes', Tween(begin: 1.0, end: 0.0))
        .thenFor(duration: const Duration(milliseconds: 100))
        .tween('eyes', Tween(begin: 0.0, end: 1.0));

  static final jumping = MovieTween()
    ..scene(duration: const Duration(milliseconds: 275), curve: Curves.easeOut)
        .tween('height', Tween(begin: 0.0, end: 1.0))
        .thenFor(
          duration: const Duration(milliseconds: 825),
          curve: Curves.bounceOut,
        )
        .tween('height', Tween(begin: 1.0, end: 0.0));

  @override
  void initState() {
    super.initState();
    updateControllers();
  }

  @override
  void didUpdateWidget(CreatureDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateControllers();
  }

  /// Every controller has its own rhythm.
  void updateControllers() {
    widget.breathes
        ? breath.mirror(duration: const Duration(milliseconds: 1600))
        : breath.playReverse();
    widget.blinks ? blink.loop(duration: blinking.duration) : blink.reset();
    widget.sways
        ? sway.mirror(duration: const Duration(milliseconds: 700))
        : sway.playReverse();
  }

  void hop() => jump
    ..reset()
    ..play(duration: jumping.duration);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hop,
      child: Creature(
        size: size.value,
        eyes: blinkMovie.value.get('eyes'),
        tilt: tilt.value,
        height: jumpMovie.value.get('height'),
      ),
    );
  }
}
