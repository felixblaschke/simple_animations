import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../brand.dart';
import '../../magazine/pad.dart';
import '../../magazine/story_layout.dart';
import 'control_demo.dart';

/// Story about [Control]: the reader is the DJ.
class ControlStory extends StatefulWidget {
  const ControlStory({super.key});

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Text(
            _control.explanation,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

extension on Control {
  String get explanation => switch (this) {
    Control.stop => 'Freezes at the current position.',
    Control.play => 'Plays from the current position to the end.',
    Control.playReverse => 'Plays from the current position to the start.',
    Control.playFromStart => 'Jumps to the start and plays to the end.',
    Control.playReverseFromEnd => 'Jumps to the end and plays to the start.',
    Control.loop => 'Starts over again and again.',
    Control.mirror => 'Goes back and forth, forever.',
  };
}
