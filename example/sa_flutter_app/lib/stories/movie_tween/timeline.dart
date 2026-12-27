import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../brand.dart';

/// Shows the [scenes] of a movie and a playhead that can be dragged.
class const Timeline({
  required final Map<String, MovieScene> scenes,
  required final Duration duration,

  /// Value between 0.0 and 1.0.
  required final double position,
  required final ValueChanged<double> onSeek,
  required final VoidCallback onSeekEnd,
  super.key,
}) extends StatelessWidget {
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
          behavior: .opaque,
          onTapDown: (details) => seek(details.localPosition),
          onTapUp: (_) => onSeekEnd(),
          onHorizontalDragUpdate: (details) => seek(details.localPosition),
          onHorizontalDragEnd: (_) => onSeekEnd(),
          child: SizedBox(
            height: _rowHeight * scenes.length,
            child: Stack(
              clipBehavior: .none,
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
                      borderRadius: .all(.circular(2)),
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

class const _SceneBar({required final String name, required final Color color})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 6),
      alignment: .centerLeft,
      decoration: BoxDecoration(color: color, borderRadius: .circular(5)),
      child: Text(
        name,
        maxLines: 1,
        overflow: .clip,
        softWrap: false,
        style: const TextStyle(
          color: brandDark,
          fontSize: 12,
          height: 1,
          fontWeight: .w800,
        ),
      ),
    );
  }
}
