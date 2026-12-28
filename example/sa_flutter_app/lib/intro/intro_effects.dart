import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../brand.dart';

/// The current state of a shockwave.
typedef Shockwave = ({double radius, double opacity});

/// The current state of squares that fly apart.
typedef Burst = ({double time, double travel, double turn, double opacity});

/// Paints everything of the intro that is not text.
class IntroEffectsPainter({
  /// Progress between 0.0 and 1.0.
  required final double charge,
  required final List<Shockwave> shockwaves,
  required final Burst explosion,
}) extends CustomPainter {
  static final _chargeSquares = _createSquares(count: 90, seed: 1);
  static final _explosionSquares = _createSquares(count: 130, seed: 2);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(.zero);
    final reach = size.longestSide * 0.75;

    if (charge < 1) {
      _paintCharge(canvas, center, reach);
    } else {
      _paintShockwaves(canvas, center, reach);
      _paintExplosion(canvas, center, reach);
    }
  }

  void _paintCharge(Canvas canvas, Offset center, double reach) {
    for (final square in _chargeSquares) {
      // every square starts at its own time, but all arrive before the bang
      final start = square.random * 0.7 - 0.2;
      final t = ((charge - start) / (1 - start)).clamp(0.0, 1.0);
      if (t == 0) continue;

      final distance = (1 - Curves.easeInQuad.transform(t)) * reach;
      final angle = square.angle + t * 2.2;
      final position = center + .fromDirection(angle, distance);
      final streak = Offset.fromDirection(angle, 12 + 110 * t * t);

      canvas.drawLine(
        position,
        position + streak,
        Paint()
          ..strokeWidth = square.size * 0.35
          ..strokeCap = .round
          ..shader =
              RadialGradient(
                colors: [square.color, square.color.withValues(alpha: 0)],
              ).createShader(
                Rect.fromCircle(center: position, radius: streak.distance),
              ),
      );
    }

    final pulse = 1 + 0.25 * sin(charge * 45);
    final radius = 46 * charge * charge * pulse;
    canvas
      ..drawCircle(
        center,
        radius * 2.4,
        Paint()
          ..color = brandColors[4].withValues(alpha: 0.7 * charge)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
      )
      ..drawCircle(center, radius, Paint()..color = Colors.white);
  }

  void _paintShockwaves(Canvas canvas, Offset center, double reach) {
    for (final (i, shockwave) in shockwaves.indexed) {
      final (:radius, :opacity) = shockwave;
      if (radius == 0 || opacity == 0) continue;

      canvas.drawCircle(
        center,
        radius * reach,
        Paint()
          ..style = .stroke
          ..strokeWidth = 60 * opacity * opacity
          ..color = brandColors[(i * 2 + 4) % brandColors.length].withValues(
            alpha: opacity,
          ),
      );
    }
  }

  void _paintExplosion(Canvas canvas, Offset center, double reach) {
    if (explosion.opacity == 0) return;

    for (final square in _explosionSquares) {
      _paintSquare(
        canvas,
        square,
        position:
            center +
            .fromDirection(
              square.angle,
              explosion.travel * reach * (0.15 + square.random),
            ) +
            Offset(0, explosion.time * explosion.time * 220),
        burst: explosion,
      );
    }
  }

  @override
  bool shouldRepaint(IntroEffectsPainter oldDelegate) =>
      charge != oldDelegate.charge ||
      !listEquals(shockwaves, oldDelegate.shockwaves) ||
      explosion != oldDelegate.explosion;
}

/// Paints squares that shoot up from the center and fall down again.
class ConfettiPainter(final Burst burst) extends CustomPainter {
  static final _squares = _createSquares(count: 60, seed: 3);

  @override
  void paint(Canvas canvas, Size size) {
    final time = burst.time;
    if (time == 0 || time == 1) return;

    for (final square in _squares) {
      final speed = 160 + 420 * square.random;
      final position =
          size.center(.zero) +
          Offset(
            cos(square.angle) * speed * burst.travel,
            -sin(square.angle).abs() * speed * time * 1.6 + 620 * time * time,
          );
      _paintSquare(canvas, square, position: position, burst: burst);
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => burst != oldDelegate.burst;
}

typedef _Square = ({
  double angle,
  double random,
  double size,
  double spin,
  Color color,
});

List<_Square> _createSquares({required int count, required int seed}) {
  final random = Random(seed);
  return [
    for (var i = 0; i < count; i++)
      (
        angle: random.nextDouble() * 2 * pi,
        random: random.nextDouble(),
        size: 6 + random.nextDouble() * 20,
        spin: (random.nextDouble() - 0.5) * 24,
        color: brandColors[i % brandColors.length],
      ),
  ];
}

void _paintSquare(
  Canvas canvas,
  _Square square, {
  required Offset position,
  required Burst burst,
}) {
  canvas
    ..save()
    ..translate(position.dx, position.dy)
    ..rotate(square.angle + square.spin * burst.turn)
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: .zero, radius: square.size / 2),
        const .circular(3),
      ),
      Paint()..color = square.color.withValues(alpha: burst.opacity),
    )
    ..restore();
}
