import 'package:material_ui/material_ui.dart';

import 'animation_mixin/animation_mixin_story.dart';
import 'builders/builders_story.dart';
import 'control/control_story.dart';
import 'curves/curves_story.dart';
import 'developer_tools/developer_tools_story.dart';
import 'movie_tween/movie_tween_story.dart';

typedef Story = ({String title, String teaser, Color color, Widget page});

/// All stories of the magazine, in reading order.
const stories = <Story>[
  (
    title: BuildersStory.title,
    teaser: 'Play, loop and mirror out of the box',
    color: BuildersStory.color,
    page: BuildersStory(),
  ),
  (
    title: CurvesStory.title,
    teaser: 'Give your animation a character',
    color: CurvesStory.color,
    page: CurvesStory(),
  ),
  (
    title: ControlStory.title,
    teaser: 'Take control while it is running',
    color: ControlStory.color,
    page: ControlStory(),
  ),
  (
    title: MovieTweenStory.title,
    teaser: 'Many properties, one timeline',
    color: MovieTweenStory.color,
    page: MovieTweenStory(),
  ),
  (
    title: AnimationMixinStory.title,
    teaser: 'Independent animations in one widget',
    color: AnimationMixinStory.color,
    page: AnimationMixinStory(),
  ),
  (
    title: DeveloperToolsStory.title,
    teaser: 'Take the intro apart, frame by frame',
    color: DeveloperToolsStory.color,
    page: DeveloperToolsStory(),
  ),
];
