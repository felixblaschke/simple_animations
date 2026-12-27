import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';

import 'scene_kit.dart';

const _smallest = 40.0;
const _biggest = 180.0;

final _size = Tween(begin: _smallest, end: _biggest);

/// Flips through still pictures: first slowly, then fast enough to look like
/// movement.
class const FlipBookScene({super.key}) extends StatelessWidget {
  static const _pictures = 8;
  static const _slowStep = 0.45;
  static const _fastStep = 0.08;
  static const _pause = 0.5;
  static const _slowEnd = _pictures * _slowStep + _pause;

  static const length = Duration(seconds: 8);

  @override
  Widget build(BuildContext context) {
    return Clock(
      seconds: length.inSeconds,
      builder: (time) {
        final isSlow = time < _slowEnd;
        final step = isSlow
            ? time ~/ _slowStep
            : (time - _slowEnd) % (_pictures * _fastStep + _pause) ~/ _fastStep;
        final current = step.clamp(0, _pictures - 1);

        return Row(
          mainAxisAlignment: .spaceEvenly,
          children: [
            Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .start,
              children: [
                Label(isSlow ? 'slow: 8 pictures' : 'fast: movement!'),
                const SizedBox(height: 14),
                for (var row = 0; row < 2; row++)
                  Row(
                    children: [
                      for (var i = row * 4; i < row * 4 + 4; i++)
                        _picture(i, isCurrent: i == current),
                    ],
                  ),
              ],
            ),
            SizedBox(
              width: _biggest,
              child: Center(child: box(_sizeOf(current))),
            ),
          ],
        );
      },
    );
  }

  double _sizeOf(int picture) => _size.transform(picture / (_pictures - 1));

  Widget _picture(int picture, {required bool isCurrent}) => Container(
    width: 76,
    height: 76,
    margin: const .only(right: 8, bottom: 8),
    alignment: .center,
    decoration: BoxDecoration(
      color: Colors.white10,
      border: .all(
        color: isCurrent ? brandYellow : Colors.transparent,
        width: 3,
      ),
    ),
    child: box(_sizeOf(picture) / 3),
  );
}

/// Asks the tween for values at different positions between begin and end.
class const TweenScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 6);
  static const _stops = [0.0, 0.25, 0.5, 0.75, 1.0];

  @override
  Widget build(BuildContext context) {
    return Clock(
      seconds: length.inSeconds,
      builder: (time) {
        // Moves to the next stop and rests there
        final position = time / 6 * _stops.length;
        final stop = position.floor().clamp(0, _stops.length - 1);
        final from = _stops[stop == 0 ? 0 : stop - 1];
        final way = Curves.easeInOut.transform(
          ((position - stop) * 2.5).clamp(0, 1),
        );
        final progress = from + (_stops[stop] - from) * way;
        final value = _size.transform(progress);

        return Row(
          mainAxisAlignment: .spaceEvenly,
          children: [
            SizedBox(
              width: 320,
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                children: [
                  Label('${(progress * 100).round()} % of the way'),
                  const SizedBox(height: 30),
                  _ValueLine(progress: progress),
                  const SizedBox(height: 30),
                  Label(
                    'value: ${value.round()}',
                    color: squareColor,
                    size: 30,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: _biggest,
              child: Center(child: box(value)),
            ),
          ],
        );
      },
    );
  }
}

/// Line from the smallest to the biggest value.
class const _ValueLine({required final double progress})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 24,
        child: Stack(
          alignment: .center,
          children: [
            Container(height: 4, color: Colors.white24),
            Align(
              alignment: Alignment(progress * 2 - 1, 0),
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: brandYellow,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      const Row(
        mainAxisAlignment: .spaceBetween,
        children: [Label('begin: 40'), Label('end: 180')],
      ),
    ],
  );
}

/// Plays the same tween with two different durations.
class const DurationScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 4);

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) => Row(
      mainAxisAlignment: .spaceEvenly,
      children: [_lane(time, seconds: 1), _lane(time, seconds: 3)],
    ),
  );

  Widget _lane(double time, {required int seconds}) {
    // Waits a moment before it starts
    final progress = ((time - 0.4) / seconds).clamp(0.0, 1.0);

    return Column(
      mainAxisAlignment: .center,
      children: [
        SizedBox(
          height: _biggest,
          child: Center(child: box(_size.transform(progress))),
        ),
        const SizedBox(height: 14),
        Label(
          seconds == 1 ? '1 second' : '$seconds seconds',
          color: progress == 1 ? brandYellow : Colors.white,
        ),
      ],
    );
  }
}

/// Shows that the builder turns one value after the other into a picture.
class const BuilderScene({super.key}) extends StatelessWidget {
  static const length = Duration(seconds: 6);
  static const _values = [40, 75, 110, 145, 180];

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) {
      final position = time / 6 * _values.length;
      final current = position.floor().clamp(0, _values.length - 1);
      final phase = position - current;
      final value = _values[current];
      // The value travels through the builder before the picture changes
      final isBuilt = phase > 0.45;
      final shown = isBuilt
          ? value
          : (current == 0 ? null : _values[current - 1]);

      return Row(
        mainAxisAlignment: .spaceEvenly,
        children: [
          _step('value', Label('$value', color: brandYellow, size: 40)),
          _arrow(isActive: phase < 0.25),
          _step(
            'builder',
            Container(
              padding: const .all(14),
              decoration: BoxDecoration(
                border: .all(
                  color: phase >= 0.2 && phase < 0.5
                      ? brandYellow
                      : Colors.white24,
                  width: 3,
                ),
              ),
              child: Label('width: $value\nheight: $value'),
            ),
          ),
          _arrow(isActive: phase >= 0.45 && phase < 0.7),
          SizedBox(
            width: _biggest,
            child: Center(child: shown == null ? null : box(shown.toDouble())),
          ),
        ],
      );
    },
  );

  Widget _step(String name, Widget child) => SizedBox(
    width: 142,
    child: Column(
      mainAxisAlignment: .center,
      children: [
        Label(name),
        SizedBox(height: 100, child: Center(child: child)),
      ],
    ),
  );

  Widget _arrow({required bool isActive}) => Icon(
    Icons.arrow_forward,
    size: 36,
    color: isActive ? brandYellow : Colors.white24,
  );
}
