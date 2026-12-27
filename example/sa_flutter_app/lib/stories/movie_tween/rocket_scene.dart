import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

const daySky = brandBlue;
const nightSky = Color(0xFF17123F);

/// Draws a rocket and the world around it.
class RocketScene extends StatelessWidget {
  const RocketScene({
    required this.time,
    required this.flame,
    required this.shake,
    required this.smoke,
    required this.altitude,
    required this.rotation,
    required this.sky,
    super.key,
  });

  /// Lets the flame flicker.
  final double time;

  /// Values between 0.0 and 1.0.
  final double flame;
  final double shake;
  final double smoke;
  final double altitude;

  final double rotation;
  final Color sky;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(size: Size.infinite, painter: _RocketPainter(this)),
    );
  }
}

class _RocketPainter extends CustomPainter {
  _RocketPainter(this.scene);

  final RocketScene scene;

  static final _stars = _randomPoints(count: 70, seed: 4);
  static final _clouds = _randomPoints(count: 7, seed: 12);
  static final _puffs = _randomPoints(count: 26, seed: 6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = scene.sky);
    _paintStars(canvas, size);
    _paintClouds(canvas, size);

    final groundTop = size.height * (0.86 + scene.altitude * 0.9);
    final rocketHeight = min(size.height * 0.42, size.width * 0.6);
    final rocketBottom = Offset(
      size.width / 2 + sin(scene.time * 1200) * scene.shake * 3,
      size.height * 0.86 -
          scene.altitude * (size.height * 0.36 - rocketHeight / 2),
    );

    canvas.drawRect(
      Rect.fromLTRB(0, groundTop, size.width, size.height * 2),
      Paint()..color = brandGreen,
    );

    canvas
      ..save()
      ..translate(rocketBottom.dx, rocketBottom.dy - rocketHeight / 2)
      ..rotate(scene.rotation)
      ..scale(rocketHeight);
    _paintRocket(canvas);
    canvas.restore();

    _paintSmoke(canvas, Offset(size.width / 2, groundTop), rocketHeight);
  }

  void _paintStars(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(
        alpha: Curves.easeIn.transform(scene.altitude),
      );
    for (final star in _stars) {
      final y = (star.dy + scene.altitude * 0.3) % 1;
      canvas.drawCircle(
        Offset(star.dx * size.width, y * size.height),
        0.8 + 1.8 * ((star.dx * 13) % 1),
        paint,
      );
    }
  }

  void _paintClouds(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (final cloud in _clouds) {
      final center = Offset(
        cloud.dx * size.width,
        (cloud.dy * 1.4 - 0.8 + scene.altitude * 2) * size.height,
      );
      for (final (dx, radius) in [(-24.0, 14.0), (0.0, 22.0), (26.0, 16.0)]) {
        canvas.drawCircle(center + Offset(dx, 14 - radius), radius, paint);
      }
    }
  }

  /// Paints the rocket around the origin with a height of 1.0.
  void _paintRocket(Canvas canvas) {
    final flicker = 1 + 0.15 * sin(scene.time * 700);
    for (final (width, length, color) in [
      (0.13, 0.42, brandOrange),
      (0.07, 0.24, brandYellow),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(-width, 0.42)
          ..quadraticBezierTo(
            0,
            0.42 + 2 * length * scene.flame * flicker,
            width,
            0.42,
          )
          ..close(),
        Paint()..color = color,
      );
    }

    canvas
      // fins
      ..drawPath(
        Path()
          ..moveTo(0, 0.1)
          ..lineTo(0.3, 0.46)
          ..lineTo(0.1, 0.4)
          ..lineTo(-0.1, 0.4)
          ..lineTo(-0.3, 0.46)
          ..close(),
        Paint()..color = brandRed,
      )
      // body
      ..drawPath(
        Path()
          ..moveTo(0, -0.5)
          ..cubicTo(0.24, -0.25, 0.2, 0.2, 0.13, 0.42)
          ..lineTo(-0.13, 0.42)
          ..cubicTo(-0.2, 0.2, -0.24, -0.25, 0, -0.5),
        Paint()..color = Colors.white,
      )
      // window
      ..drawCircle(const Offset(0, -0.1), 0.085, Paint()..color = brandDark)
      ..drawCircle(const Offset(0, -0.1), 0.055, Paint()..color = brandBlue);
  }

  void _paintSmoke(Canvas canvas, Offset ground, double reach) {
    if (scene.smoke == 0 || scene.smoke == 1) return;

    final spread = Curves.easeOut.transform(scene.smoke);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9 * (1 - scene.smoke));
    for (final puff in _puffs) {
      canvas.drawCircle(
        ground +
            Offset(
              (puff.dx - 0.5) * reach * 2.4 * spread,
              -puff.dy * reach * 0.25 * spread,
            ),
        reach * (0.05 + 0.13 * puff.dy * spread),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RocketPainter oldDelegate) => scene != oldDelegate.scene;
}

List<Offset> _randomPoints({required int count, required int seed}) {
  final random = Random(seed);
  return [
    for (var i = 0; i < count; i++)
      Offset(random.nextDouble(), random.nextDouble()),
  ];
}
