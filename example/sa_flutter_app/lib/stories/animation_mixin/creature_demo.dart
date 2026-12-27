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
  late final eyes = Tween(
    begin: 1.0,
    end: 0.0,
  ).chain(CurveTween(curve: const Interval(0.94, 1))).animate(blink);
  late final tilt = Tween(
    begin: 0.0,
    end: 1.0,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(sway);
  late final height = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.bounceOut)),
      weight: 3,
    ),
  ]).animate(jump);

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
    widget.blinks
        ? blink.loop(duration: const Duration(milliseconds: 2300))
        : blink.reset();
    widget.sways
        ? sway.mirror(duration: const Duration(milliseconds: 700))
        : sway.playReverse();
  }

  void hop() => jump
    ..reset()
    ..play(duration: const Duration(milliseconds: 1100));

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hop,
      child: Creature(
        size: size.value,
        eyes: eyes.value,
        tilt: tilt.value,
        height: height.value,
      ),
    );
  }
}
