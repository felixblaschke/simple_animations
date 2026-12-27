import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../brand.dart';

/// Paints everything of the intro that is not text.
class IntroEffectsPainter extends CustomPainter {
  IntroEffectsPainter({
    required this.charge,
    required this.shockwave,
    required this.explosion,
  });

  /// Progress values between 0.0 and 1.0.
  final double charge;
  final double shockwave;
  final double explosion;

  static final _chargeSquares = _createSquares(count: 90, seed: 1);
  static final _explosionSquares = _createSquares(count: 130, seed: 2);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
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
      final position = center + Offset.fromDirection(angle, distance);
      final streak = Offset.fromDirection(angle, 12 + 110 * t * t);

      canvas.drawLine(
        position,
        position + streak,
        Paint()
          ..strokeWidth = square.size * 0.35
          ..strokeCap = StrokeCap.round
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
    for (var i = 0; i < 3; i++) {
      final t = ((shockwave - i * 0.12) / (1 - i * 0.12)).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;

      canvas.drawCircle(
        center,
        Curves.easeOutCubic.transform(t) * reach,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 60 * (1 - t) * (1 - t)
          ..color = brandColors[(i * 2 + 4) % brandColors.length].withValues(
            alpha: 1 - t,
          ),
      );
    }
  }

  void _paintExplosion(Canvas canvas, Offset center, double reach) {
    if (explosion == 1) return;

    final travel = Curves.easeOutExpo.transform(explosion);
    for (final square in _explosionSquares) {
      _paintSquare(
        canvas,
        square,
        position:
            center +
            Offset.fromDirection(
              square.angle,
              travel * reach * (0.15 + square.random),
            ) +
            Offset(0, explosion * explosion * 220),
        progress: explosion,
      );
    }
  }

  @override
  bool shouldRepaint(IntroEffectsPainter oldDelegate) =>
      charge != oldDelegate.charge ||
      shockwave != oldDelegate.shockwave ||
      explosion != oldDelegate.explosion;
}

/// Paints squares that shoot up from the center and fall down again.
class ConfettiPainter extends CustomPainter {
  ConfettiPainter({required this.progress});

  final double progress;

  static final _squares = _createSquares(count: 60, seed: 3);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0 || progress == 1) return;

    for (final square in _squares) {
      final speed = 160 + 420 * square.random;
      final position =
          size.center(Offset.zero) +
          Offset(
            cos(square.angle) * speed * Curves.easeOut.transform(progress),
            -sin(square.angle).abs() * speed * progress * 1.6 +
                620 * progress * progress,
          );
      _paintSquare(canvas, square, position: position, progress: progress);
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) =>
      progress != oldDelegate.progress;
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
  required double progress,
}) {
  final fade = 1 - Curves.easeInQuad.transform(progress);
  canvas
    ..save()
    ..translate(position.dx, position.dy)
    ..rotate(square.angle + square.spin * Curves.easeOut.transform(progress))
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: Offset.zero, radius: square.size / 2),
        const Radius.circular(3),
      ),
      Paint()..color = square.color.withValues(alpha: fade),
    )
    ..restore();
}
