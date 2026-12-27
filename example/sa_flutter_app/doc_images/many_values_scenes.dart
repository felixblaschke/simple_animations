import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';
import 'package:simple_animations/simple_animations.dart';

import 'scene_kit.dart';

/// When a property changes, in seconds.
typedef Track = ({String name, double begin, double end, Color color});

const Track sizeTrack = (name: 'size', begin: 0, end: 1, color: brandGreen);
const Track colorTrack = (name: 'color', begin: 0, end: 1, color: brandPurple);
const Track angleTrack = (name: 'angle', begin: 1, end: 2, color: brandOrange);
const Track earlyAngleTrack = (
  name: 'angle',
  begin: 0.5,
  end: 1.5,
  color: brandOrange,
);

/// Plays a [movie] next to its timeline.
class const TimelineScene(
  final MovieTween movie, {
  required final List<Track> tracks,
  super.key,
}) extends StatelessWidget {
  static const length = Duration(seconds: 4);
  static const _secondWidth = 135.0;
  static const _nameWidth = 70.0;
  static const _trackHeight = 44.0;

  @override
  Widget build(BuildContext context) => Clock(
    seconds: length.inSeconds,
    builder: (time) {
      final seconds = movie.duration.inMilliseconds / 1000;
      final now = (time - 0.5).clamp(0.0, seconds);
      final values = movie.transform(now / seconds);

      return Row(
        mainAxisAlignment: .spaceEvenly,
        children: [
          SizedBox(
            width: _nameWidth + 2 * _secondWidth + 20,
            height: tracks.length * _trackHeight + 40,
            child: Stack(
              children: [
                for (final (i, track) in tracks.indexed) ...[
                  Positioned(
                    top: i * _trackHeight + 9,
                    child: Label(track.name),
                  ),
                  Positioned(
                    top: i * _trackHeight + 6,
                    left: _nameWidth + track.begin * _secondWidth,
                    width: (track.end - track.begin) * _secondWidth,
                    height: 32,
                    child: ColoredBox(color: track.color),
                  ),
                ],
                for (var second = 0; second <= 2; second++)
                  Positioned(
                    bottom: 0,
                    left: _nameWidth + second * _secondWidth - 5,
                    child: Label('${second}s', color: Colors.white54, size: 16),
                  ),
                Positioned(
                  top: 0,
                  bottom: 28,
                  left: _nameWidth + now * _secondWidth - 2,
                  width: 4,
                  child: const ColoredBox(color: Colors.white),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 180,
            child: Center(
              child: Transform.rotate(
                angle: tracks.length > 2 ? values.get('angle') : 0,
                child: box(values.get('size'), color: values.get('color')),
              ),
            ),
          ),
        ],
      );
    },
  );
}
