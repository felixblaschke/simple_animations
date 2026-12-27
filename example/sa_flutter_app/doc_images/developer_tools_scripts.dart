import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'cursor.dart';

/// Shows how to use the toolbar of the developer tools.

const toolsSize = Size(480, 340);

/// The toolbar needs a moment to connect.
const toolsSkip = Duration(milliseconds: 160);

final pauseSteps = [..._click(Icons.play_arrow, at: 1.6, caption: 'pause')];

/// Drags the slider back and forth. The animation has to be paused.
final scrubSteps = [
  CursorStep(
    at: 2.7,
    target: (tester) =>
        _onSlider(tester, tester.widget<Slider>(find.byType(Slider)).value),
    pressed: true,
  ),
  CursorStep(at: 4.0, target: _sliderAt(0.95), pressed: true, caption: 'scrub'),
  CursorStep(at: 5.2, target: _sliderAt(0.1), pressed: true),
  CursorStep(at: 6.1, target: _sliderAt(0.6), pressed: true),
  CursorStep(at: 6.4, target: _sliderAt(0.6)),
];

/// Plays the paused animation at half of its speed.
List<CursorStep> slowMotionSteps({required double from}) => [
  ..._click(Icons.fast_rewind, at: from + 0.7, caption: 'slow motion'),
  ..._click(Icons.play_arrow, at: from + 1.6),
];

/// Slows the running animation down, two times.
final slowDownSteps = [
  ..._click(Icons.fast_rewind, at: 1.6, caption: 'half speed'),
  CursorStep(
    at: 3.4,
    target: (tester) => tester.getCenter(find.byIcon(Icons.fast_rewind)),
    pressed: true,
    caption: 'quarter speed',
  ),
  CursorStep(
    at: 3.6,
    target: (tester) => tester.getCenter(find.byIcon(Icons.fast_rewind)),
  ),
];

/// Limits the animation to the part between 40 % and 80 %.
final rangeSteps = [
  ..._click(Icons.play_arrow, at: 1.0, caption: 'pause'),
  CursorStep(
    at: 1.9,
    target: _sliderAt(0.4),
    pressed: true,
    caption: 'mark the beginning',
  ),
  CursorStep(at: 2.1, target: _sliderAt(0.4)),
  ..._click(Icons.keyboard_tab, at: 2.9),
  CursorStep(
    at: 3.8,
    target: _sliderAt(0.8),
    pressed: true,
    caption: 'mark the end',
  ),
  CursorStep(at: 4.0, target: _sliderAt(0.8)),
  ..._click(Icons.keyboard_tab, at: 4.8, isLast: true),
  ..._click(Icons.play_arrow, at: 5.8, caption: 'play this part'),
];

List<CursorStep> _click(
  IconData icon, {
  required double at,
  String? caption,
  bool isLast = false,
}) {
  Offset target(WidgetTester tester) {
    final icons = find.byIcon(icon);
    return tester.getCenter(isLast ? icons.last : icons.first);
  }

  return [
    CursorStep(at: at, target: target, pressed: true, caption: caption),
    CursorStep(at: at + 0.2, target: target),
  ];
}

Offset Function(WidgetTester) _sliderAt(double value) =>
    (tester) => _onSlider(tester, value);

Offset _onSlider(WidgetTester tester, double value) {
  const padding = 24;
  final slider = tester.getRect(find.byType(Slider));
  return Offset(
    slider.left + padding + value * (slider.width - 2 * padding),
    slider.center.dy,
  );
}
