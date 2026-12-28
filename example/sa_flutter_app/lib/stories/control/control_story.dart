import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../brand.dart';
import '../../magazine/appear.dart';
import '../../magazine/pad.dart';
import '../../magazine/story_layout.dart';
import 'control_demo.dart';

/// Story about [Control]: the reader is the DJ.
class const ControlStory({super.key}) extends StatefulWidget {
  static const title = 'Be the DJ';
  static const color = brandYellow;

  @override
  State<ControlStory> createState() => _ControlStoryState();
}

class _ControlStoryState extends State<ControlStory> {
  var _control = Control.loop;

  @override
  Widget build(BuildContext context) {
    return StoryLayout(
      color: ControlStory.color,
      topic: 'CustomAnimationBuilder',
      title: ControlStory.title,
      text:
          'An animation is like a record: you decide how it plays. '
          'Pass a Control and change it whenever you like.',
      stage: ControlDemo(control: _control),
      sourceAsset: 'lib/stories/control/control_demo.dart',
      controls: Column(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final control in Control.values)
                Pad(
                  label: control.name,
                  isSelected: control == _control,
                  onTap: () => setState(() => _control = control),
                ),
            ],
          ),
          Appear(
            key: ValueKey(_control),
            child: Text(
              _control.explanation,
              style: const TextStyle(fontWeight: .w600),
            ),
          ),
        ],
      ),
    );
  }
}

extension on Control {
  String get explanation => switch (this) {
    .stop => 'Freezes at the current position.',
    .play => 'Plays from the current position to the end.',
    .playReverse => 'Plays from the current position to the start.',
    .playFromStart => 'Jumps to the start and plays to the end.',
    .playReverseFromEnd => 'Jumps to the end and plays to the start.',
    .loop => 'Starts over again and again.',
    .mirror => 'Goes back and forth, forever.',
  };
}
