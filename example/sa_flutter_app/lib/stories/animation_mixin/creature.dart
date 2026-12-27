import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// Draws a cute square creature.
class Creature extends StatelessWidget {
  const Creature({
    required this.size,
    required this.eyes,
    required this.tilt,
    required this.height,
    super.key,
  });

  /// 1.0 is the normal size.
  final double size;

  /// How far the eyes are open, between 0.0 and 1.0.
  final double eyes;

  /// How far it leans to the side, between 0.0 and 1.0.
  final double tilt;

  /// How high it is in the air, between 0.0 and 1.0.
  final double height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _CreaturePainter(this));
}

class _CreaturePainter extends CustomPainter {
  _CreaturePainter(this.creature);

  final Creature creature;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = min(size.width * 0.6, size.height * 0.5);
    final ground = Offset(size.width / 2, size.height * 0.88);

    // The shadow gets smaller while it is in the air
    canvas.drawOval(
      Rect.fromCenter(
        center: ground,
        width: unit * (1.1 - 0.5 * creature.height),
        height: unit * 0.12,
      ),
      Paint()..color = brandDark.withValues(alpha: 0.25),
    );

    canvas
      ..save()
      ..translate(ground.dx, ground.dy - creature.height * unit * 0.6)
      ..rotate(creature.tilt * 0.14)
      // breathing in makes it taller and a bit slimmer
      ..scale(unit * (2 - creature.size), unit * creature.size);
    _paintBody(canvas);
    canvas.restore();
  }

  /// Paints the body above the origin with a size of 1.0.
  void _paintBody(Canvas canvas) {
    final dark = Paint()..color = brandDark;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-0.5, -1, 0.5, 0),
        const Radius.circular(0.22),
      ),
      Paint()..color = brandYellow,
    );

    for (final side in [-1, 1]) {
      final eye = Offset(side * 0.2, -0.62);
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: eye,
            width: 0.15,
            height: 0.02 + 0.2 * creature.eyes,
          ),
          dark,
        )
        ..drawCircle(
          eye + Offset(0.02, -0.045 * creature.eyes),
          0.028 * creature.eyes,
          Paint()..color = Colors.white,
        )
        // cheek
        ..drawCircle(
          Offset(side * 0.33, -0.42),
          0.07,
          Paint()..color = brandRed.withValues(alpha: 0.6),
        );
    }

    // The mouth opens during a jump
    canvas.drawPath(
      Path()
        ..moveTo(-0.12, -0.42)
        ..quadraticBezierTo(0, -0.28 + 0.3 * creature.height, 0.12, -0.42)
        ..close(),
      dark,
    );
  }

  @override
  bool shouldRepaint(_CreaturePainter oldDelegate) => true;
}
