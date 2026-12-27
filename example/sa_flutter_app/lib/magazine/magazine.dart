import 'package:material_ui/material_ui.dart';

import '../stories/stories.dart';
import 'cover.dart';
import 'flip_pager.dart';

/// A magazine about Simple Animations: a cover, followed by one page per story.
class Magazine extends StatefulWidget {
  const Magazine({required this.onReplayIntro, super.key});

  final VoidCallback onReplayIntro;

  @override
  State<Magazine> createState() => _MagazineState();
}

class _MagazineState extends State<Magazine> {
  // Keep the page widgets, so that flipping does not rebuild their animations
  late final _pages = [
    Cover(onReplayIntro: () => widget.onReplayIntro()),
    for (final story in stories) story.page,
  ];

  @override
  Widget build(BuildContext context) => FlipPager(pages: _pages);
}
