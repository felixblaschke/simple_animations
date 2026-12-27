import 'package:material_ui/material_ui.dart';

import 'control/control_story.dart';

typedef Story = ({String title, String teaser, Color color, Widget page});

/// All stories of the magazine, in reading order.
const stories = <Story>[
  (
    title: ControlStory.title,
    teaser: 'Play, reverse, loop: take control of an animation',
    color: ControlStory.color,
    page: ControlStory(),
  ),
];
