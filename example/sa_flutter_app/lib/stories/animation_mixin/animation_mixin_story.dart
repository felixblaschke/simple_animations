import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../magazine/pad.dart';
import '../../magazine/story_layout.dart';
import 'creature_demo.dart';

/// Story about [AnimationMixin] and its many controllers.
class AnimationMixinStory extends StatefulWidget {
  const AnimationMixinStory({super.key});

  static const title = 'It’s alive!';
  static const color = brandPurple;

  @override
  State<AnimationMixinStory> createState() => _AnimationMixinStoryState();
}

class _AnimationMixinStoryState extends State<AnimationMixinStory> {
  var _breathes = true;
  var _blinks = true;
  var _sways = false;

  @override
  Widget build(BuildContext context) {
    return StoryLayout(
      color: AnimationMixinStory.color,
      topic: 'AnimationMixin',
      title: AnimationMixinStory.title,
      text:
          'Life has many rhythms. The AnimationMixin gives your widget as many '
          'controllers as it needs, and cleans them up for you.\n\n'
          'Tap the creature to make it jump.',
      sourceAsset: 'lib/stories/animation_mixin/creature_demo.dart',
      stage: CreatureDemo(breathes: _breathes, blinks: _blinks, sways: _sways),
      controls: PadGroup(
        caption: 'controllers',
        pads: [
          Pad(
            label: 'breath',
            isSelected: _breathes,
            onTap: () => setState(() => _breathes = !_breathes),
          ),
          Pad(
            label: 'blink',
            isSelected: _blinks,
            onTap: () => setState(() => _blinks = !_blinks),
          ),
          Pad(
            label: 'sway',
            isSelected: _sways,
            onTap: () => setState(() => _sways = !_sways),
          ),
        ],
      ),
    );
  }
}
