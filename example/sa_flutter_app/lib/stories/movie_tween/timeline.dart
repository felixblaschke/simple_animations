import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../brand.dart';

/// Shows the [scenes] of a movie and a playhead that can be dragged.
class Timeline extends StatelessWidget {
  const Timeline({
    required this.scenes,
    required this.duration,
    required this.position,
    required this.onSeek,
    required this.onSeekEnd,
    super.key,
  });

  final Map<String, MovieScene> scenes;
  final Duration duration;

  /// Value between 0.0 and 1.0.
  final double position;
  final ValueChanged<double> onSeek;
  final VoidCallback onSeekEnd;

  static const _rowHeight = 22.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        double toX(Duration time) =>
            width * time.inMicroseconds / duration.inMicroseconds;
        void seek(Offset point) => onSeek((point.dx / width).clamp(0.0, 1.0));

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => seek(details.localPosition),
          onTapUp: (_) => onSeekEnd(),
          onHorizontalDragUpdate: (details) => seek(details.localPosition),
          onHorizontalDragEnd: (_) => onSeekEnd(),
          child: SizedBox(
            height: _rowHeight * scenes.length,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (i, MapEntry(key: name, value: scene))
                    in scenes.entries.indexed)
                  Positioned(
                    left: toX(scene.begin),
                    width: toX(scene.duration),
                    top: i * _rowHeight,
                    height: _rowHeight - 3,
                    child: _SceneBar(
                      name: name,
                      color: brandColors[i % brandColors.length],
                    ),
                  ),
                Positioned(
                  left: position * width - 2,
                  width: 4,
                  top: -6,
                  bottom: -3,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SceneBar extends StatelessWidget {
  const _SceneBar({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
        style: const TextStyle(
          color: brandDark,
          fontSize: 12,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
