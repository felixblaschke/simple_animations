import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';

/// Endless wave of colorful squares. Tap to send a ripple through it.
class CoverArt extends StatefulWidget {
  const CoverArt({super.key});

  @override
  State<CoverArt> createState() => _CoverArtState();
}

class _CoverArtState extends State<CoverArt> with AnimationMixin {
  late final AnimationController _wave;
  late final AnimationController _ripple;

  var _rippleCenter = Offset.zero;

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
      ..play(duration: const Duration(milliseconds: 1400));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: _startRipple,
      child: CustomPaint(
        painter: _SquaresPainter(
          wave: _wave.value,
          ripple: _ripple.value,
          rippleCenter: _rippleCenter,
        ),
      ),
    );
  }
}

class _SquaresPainter extends CustomPainter {
  _SquaresPainter({
    required this.wave,
    required this.ripple,
    required this.rippleCenter,
  });

  final double wave;
  final double ripple;
  final Offset rippleCenter;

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
              Rect.fromCircle(center: Offset.zero, radius: cell / 2 * scale),
              Radius.circular(cell * 0.12),
            ),
            Paint()..color = Color.lerp(color, Colors.white, boost * 0.8)!,
          )
          ..restore();
      }
    }
  }

  /// Returns 1.0 if the ripple is exactly at [point] and 0.0 if it is far away.
  double _rippleBoost(Offset point, {required double reach}) {
    if (ripple == 0 || ripple == 1) return 0;

    final radius = Curves.easeOut.transform(ripple) * reach * 1.2;
    final distance = ((point - rippleCenter).distance - radius).abs();
    return max(0, 1 - distance / 90) * (1 - ripple);
  }

  @override
  bool shouldRepaint(_SquaresPainter oldDelegate) => true;
}
