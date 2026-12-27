import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// Moves the [child] along a vertical line.
class Elevator extends StatelessWidget {
  const Elevator({required this.height, required this.child, super.key});

  /// 0.0 is the bottom and 1.0 is the top. The curve may exceed these values.
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Container(width: 3, color: brandDark.withValues(alpha: 0.2)),
        ),
        // leaves some space for curves that overshoot
        Align(alignment: Alignment(0, 0.65 - 1.3 * height), child: child),
      ],
    );
  }
}

class ElevatorCar extends StatelessWidget {
  const ElevatorCar({required this.index, super.key});

  final int index;

  static const _colors = [brandDark, brandYellow, Colors.white];

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.8,
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _colors[index % _colors.length],
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
