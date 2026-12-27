import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// Moves the [child] along a vertical line.
class const Elevator({
  /// 0.0 is the bottom and 1.0 is the top. The curve may exceed these values.
  required final double height,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: .expand,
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

class const ElevatorCar({required final int index, super.key})
    extends StatelessWidget {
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
            borderRadius: .circular(8),
          ),
        ),
      ),
    );
  }
}
