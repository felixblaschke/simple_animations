import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../magazine/story_layout.dart';
import 'developer_tools_demo.dart';

/// Story about the developer tools: the making-of of the intro.
class DeveloperToolsStory extends StatelessWidget {
  const DeveloperToolsStory({super.key});

  static const title = 'Behind the scenes';
  static const color = brandBlue;

  @override
  Widget build(BuildContext context) {
    return const StoryLayout(
      color: color,
      topic: 'AnimationDeveloperTools',
      title: title,
      text:
          'Remember the intro? Pause it, slow it down or drag the slider '
          'through the explosion. The two arrows on the right repeat only a '
          'part of it, so you can polish the details.',
      sourceAsset: 'lib/stories/developer_tools/developer_tools_demo.dart',
      stage: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        child: DeveloperToolsDemo(),
      ),
    );
  }
}
