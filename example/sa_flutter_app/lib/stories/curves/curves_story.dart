import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../magazine/pad.dart';
import '../../magazine/story_layout.dart';
import 'curves_demo.dart';

/// Story about curves and delays.
class CurvesStory extends StatefulWidget {
  const CurvesStory({super.key});

  static const title = 'Feel the curve';
  static const color = brandRed;

  @override
  State<CurvesStory> createState() => _CurvesStoryState();
}

class _CurvesStoryState extends State<CurvesStory> {
  static const _curves = {
    'linear': Curves.linear,
    'easeInOut': Curves.easeInOut,
    'easeOutBack': Curves.easeOutBack,
    'bounceOut': Curves.bounceOut,
    'elasticOut': Curves.elasticOut,
  };
  static const _delays = [0, 60, 150];

  var _curve = 'easeInOut';
  var _delay = 60;
  var _wasVisible = false;

  @override
  Widget build(BuildContext context) {
    // Delays also run out while the page is still flipping. That is why the
    // squares start over as soon as the page is completely visible.
    _wasVisible |= TickerMode.valuesOf(context).enabled;

    return StoryLayout(
      color: CurvesStory.color,
      topic: 'curve and delay',
      title: CurvesStory.title,
      text:
          'Same way, same time, totally different mood. Change the curve while '
          'the squares are moving. A small delay turns them into a wave.',
      sourceAsset: 'lib/stories/curves/curves_demo.dart',
      stage: CurvesDemo(
        // The delay is only used at the start, so a new one needs a restart
        key: ValueKey((_delay, _wasVisible)),
        curve: _curves[_curve]!,
        delay: Duration(milliseconds: _delay),
      ),
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          PadGroup(
            caption: 'curve',
            pads: [
              for (final MapEntry(key: name, value: curve) in _curves.entries)
                Pad(
                  label: name,
                  icon: (color) => CustomPaint(
                    size: const Size(20, 14),
                    painter: _CurvePainter(curve, color),
                  ),
                  isSelected: name == _curve,
                  onTap: () => setState(() => _curve = name),
                ),
            ],
          ),
          PadGroup(
            caption: 'delay',
            pads: [
              for (final delay in _delays)
                Pad(
                  label: '$delay ms',
                  isSelected: delay == _delay,
                  onTap: () => setState(() => _delay = delay),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Draws the graph of a [curve].
class _CurvePainter extends CustomPainter {
  _CurvePainter(this.curve, this.color);

  final Curve curve;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= 1; x += 0.04) {
      path.lineTo(x * size.width, size.height * (1 - curve.transform(x)));
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_CurvePainter oldDelegate) =>
      curve != oldDelegate.curve || color != oldDelegate.color;
}
