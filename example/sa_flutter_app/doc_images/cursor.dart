import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';

/// Tells the cursor to arrive at a target [at] a point in time (in seconds).
/// The mouse button stays [pressed] until the next step arrives. The [caption]
/// is visible from the start of this step.
class const CursorStep({
  required final double at,
  required final Offset Function(WidgetTester tester) target,
  final bool pressed = false,
  final String? caption,
});

/// Moves a mouse cursor through the scene and sends its events to the widgets.
class Cursor(final WidgetTester _tester, final List<CursorStep> _script)
    extends ChangeNotifier {
  var position = const Offset(-50, -50);
  var isPressed = false;
  String? caption;

  var _next = 0;
  var _startTime = 0.0;
  Offset? _startPosition;
  TestGesture? _gesture;

  Future<void> moveTo(double time) async {
    while (_next < _script.length) {
      final step = _script[_next];
      final target = step.target(_tester);
      final start = _startPosition ??= _next == 0
          ? Offset(target.dx + 60, target.dy + 120)
          : position;
      caption = step.caption ?? caption;

      final way = ((time - _startTime) / (step.at - _startTime)).clamp(
        0.0,
        1.0,
      );
      position = Offset.lerp(start, target, Curves.easeInOut.transform(way))!;
      if (isPressed) await _gesture!.moveTo(position);
      if (way < 1) break;

      if (step.pressed && !isPressed) {
        _gesture = await _tester.startGesture(position, kind: .mouse);
      } else if (!step.pressed && isPressed) {
        await _gesture!.up();
      }
      isPressed = step.pressed;
      _startTime = step.at;
      _startPosition = null;
      _next++;
    }
    notifyListeners();
  }
}

/// Paints the [cursor] and its caption on top of the [child].
class const CursorLayer(
  final Cursor cursor, {
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      ListenableBuilder(
        listenable: cursor,
        builder: (context, _) => IgnorePointer(
          child: Stack(
            children: [
              if (cursor.caption case final caption?)
                Align(
                  alignment: .topCenter,
                  child: Padding(
                    padding: const .all(16),
                    child: Text(
                      caption,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: brandYellow,
                        fontSize: 22,
                        fontWeight: .w700,
                        decoration: .none,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: cursor.position.dx - 20,
                top: cursor.position.dy - 20,
                child: CustomPaint(
                  size: const Size.square(40),
                  painter: _CursorPainter(isPressed: cursor.isPressed),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _CursorPainter({required final bool isPressed}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tip = size.center(.zero);
    if (isPressed) {
      canvas.drawCircle(
        tip,
        18,
        Paint()..color = brandYellow.withValues(alpha: 0.6),
      );
    }
    final arrow = Path()
      ..addPolygon([
        for (final (x, y) in const [
          (0.0, 0.0),
          (0.0, 23.0),
          (5.5, 18.0),
          (9.5, 27.0),
          (13.5, 25.2),
          (9.5, 16.5),
          (17.0, 16.0),
        ])
          tip + Offset(x, y),
      ], true);
    canvas
      ..drawPath(arrow, Paint()..color = Colors.white)
      ..drawPath(
        arrow,
        Paint()
          ..color = Colors.black
          ..style = .stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_CursorPainter oldPainter) =>
      isPressed != oldPainter.isPressed;
}
