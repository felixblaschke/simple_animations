import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// A vinyl record.
class Record extends StatelessWidget {
  const Record({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _RecordPainter(), size: Size.infinite);
}

class _RecordPainter extends CustomPainter {
  const _RecordPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(center, radius, Paint()..color = brandDark);

    // grooves
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.12);
    for (var r = 0.46; r < 0.96; r += 0.05) {
      canvas.drawCircle(center, radius * r, groove);
    }

    // two reflections that make the rotation visible
    final reflection = Paint()..color = Colors.white.withValues(alpha: 0.12);
    final disc = Rect.fromCircle(center: center, radius: radius * 0.97);
    canvas
      ..drawArc(disc, -0.25, 0.5, true, reflection)
      ..drawArc(disc, pi - 0.25, 0.5, true, reflection);

    // label
    final label = Rect.fromCircle(center: center, radius: radius * 0.38);
    final slice = 2 * pi / brandColors.length;
    for (final (i, color) in brandColors.indexed) {
      canvas.drawArc(label, i * slice, slice, true, Paint()..color = color);
    }
    canvas.drawCircle(center, radius * 0.05, Paint()..color = brandDark);
  }

  @override
  bool shouldRepaint(_RecordPainter oldDelegate) => false;
}

/// Draws a ring around the [child] that shows the [progress].
class RecordProgress extends StatelessWidget {
  const RecordProgress({
    required this.progress,
    required this.child,
    super.key,
  });

  /// Value between 0.0 and 1.0.
  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _ProgressPainter(progress),
          child: Padding(padding: const EdgeInsets.all(28), child: child),
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 12;
    final angle = progress * 2 * pi - pi / 2;

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawCircle(
        center,
        radius,
        line..color = brandDark.withValues(alpha: 0.12),
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        progress * 2 * pi,
        false,
        line..color = brandRed,
      )
      ..drawCircle(
        center + Offset.fromDirection(angle, radius),
        12,
        Paint()..color = brandRed,
      );
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
