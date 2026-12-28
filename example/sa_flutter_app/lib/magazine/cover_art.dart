import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';

/// Endless wave of colorful squares. Tap to send a ripple through it.
class const CoverArt({super.key}) extends StatefulWidget {
  @override
  State<CoverArt> createState() => _CoverArtState();
}

class _CoverArtState extends State<CoverArt> with AnimationMixin {
  late final AnimationController _wave;
  late final AnimationController _ripple;

  var _rippleCenter = Offset.zero;

  /// The ripple gets weaker while it spreads out.
  static final _rippleMovie = MovieTween()
    ..scene(duration: const Duration(milliseconds: 1400))
        .tween('radius', Tween(begin: 0.0, end: 1.2), curve: Curves.easeOut)
        .tween('strength', Tween(begin: 1.0, end: 0.0));

  @override
  void initState() {
    _wave = createController()..loop(duration: const Duration(seconds: 6));
    _ripple = createController();
    super.initState();
  }

  void _startRipple(TapUpDetails details) {
    _rippleCenter = details.localPosition;
    _ripple
      ..reset()
      ..play(duration: _rippleMovie.duration);
  }

  @override
  Widget build(BuildContext context) {
    final ripple = _rippleMovie.transform(_ripple.value);

    return GestureDetector(
      behavior: .opaque,
      onTapUp: _startRipple,
      child: CustomPaint(
        painter: _SquaresPainter(
          wave: _wave.value,
          rippleRadius: ripple.get('radius'),
          rippleStrength: ripple.get('strength'),
          rippleCenter: _rippleCenter,
        ),
      ),
    );
  }
}

class _SquaresPainter({
  required final double wave,
  required final double rippleRadius,
  required final double rippleStrength,
  required final Offset rippleCenter,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final columns = max(1, (size.width / 44).round());
    final cell = size.width / columns;
    final rows = max(1, (size.height / cell).floor());
    final top = (size.height - rows * cell) / 2;

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final center = Offset((column + 0.5) * cell, top + (row + 0.5) * cell);
        // two waves that cross each other
        final height =
            sin(2 * pi * wave + column * 0.45 + row * 0.25) *
            cos(2 * pi * wave - row * 0.55 + column * 0.12);
        final boost = _rippleBoost(center, reach: size.longestSide);
        final scale = 0.5 + 0.3 * height + 0.5 * boost;
        final color = brandColors[(column + row) % brandColors.length];

        canvas
          ..save()
          ..translate(center.dx, center.dy)
          ..rotate(height * 0.9 + boost * pi / 2)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: .zero, radius: cell / 2 * scale),
              .circular(cell * 0.12),
            ),
            Paint()..color = Color.lerp(color, Colors.white, boost * 0.8)!,
          )
          ..restore();
      }
    }
  }

  /// Returns 1.0 if the ripple is exactly at [point] and 0.0 if it is far away.
  double _rippleBoost(Offset point, {required double reach}) {
    if (rippleRadius == 0 || rippleStrength == 0) return 0;

    final radius = rippleRadius * reach;
    final distance = ((point - rippleCenter).distance - radius).abs();
    return max(0, 1 - distance / 90) * rippleStrength;
  }

  @override
  bool shouldRepaint(_SquaresPainter oldDelegate) => true;
}
