import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../magazine/story_layout.dart';
import 'rocket_demo.dart';

/// Story about [MovieTween]: a rocket flight in four scenes.
class const MovieTweenStory({super.key}) extends StatelessWidget {
  static const title = 'Direct a movie';
  static const color = brandDark;

  @override
  Widget build(BuildContext context) {
    return const StoryLayout(
      color: color,
      topic: 'MovieTween',
      title: title,
      text:
          'Flame, smoke, sky and rocket: a MovieTween animates them all on one '
          'timeline. Split it into scenes, chain them or let them overlap.\n\n'
          'Drag the white playhead to travel through time.',
      sourceAsset: 'lib/stories/movie_tween/rocket_demo.dart',
      stage: RocketDemo(),
    );
  }
}
