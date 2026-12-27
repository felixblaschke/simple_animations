import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../magazine/pad.dart';
import '../../magazine/story_layout.dart';
import 'builders_demo.dart';

/// Story about the widgets that play an animation out of the box.
class BuildersStory extends StatefulWidget {
  const BuildersStory({super.key});

  static const title = 'Ready to roll';
  static const color = brandGreen;

  @override
  State<BuildersStory> createState() => _BuildersStoryState();
}

class _BuildersStoryState extends State<BuildersStory> {
  static const _durations = [500, 1000, 2000];

  var _milliseconds = 2000;
  var _isStopMotion = false;
  var _run = 0;

  /// Applies the change and plays all animations from the start.
  void _restart(VoidCallback change) => setState(() {
    change();
    _run++;
  });

  @override
  Widget build(BuildContext context) {
    return StoryLayout(
      color: BuildersStory.color,
      topic: 'Play-, Loop- and MirrorAnimationBuilder',
      title: BuildersStory.title,
      text:
          'A tween says what changes, a duration says how long it takes. '
          'Then pick the widget: play it once, start over or roll back again.',
      sourceAsset: 'lib/stories/builders/builders_demo.dart',
      stage: BuildersDemo(
        key: ValueKey(_run),
        duration: Duration(milliseconds: _milliseconds),
        fps: _isStopMotion ? 8 : null,
      ),
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          PadGroup(
            caption: 'duration',
            pads: [
              for (final duration in _durations)
                Pad(
                  label: '$duration ms',
                  isSelected: duration == _milliseconds,
                  onTap: () => _restart(() => _milliseconds = duration),
                ),
            ],
          ),
          PadGroup(
            caption: 'fps',
            pads: [
              Pad(
                label: 'smooth',
                isSelected: !_isStopMotion,
                onTap: () => _restart(() => _isStopMotion = false),
              ),
              Pad(
                label: '8',
                isSelected: _isStopMotion,
                onTap: () => _restart(() => _isStopMotion = true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
