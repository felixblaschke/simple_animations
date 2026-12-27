import 'package:material_ui/material_ui.dart';

import '../brand.dart';
import '../stories/stories.dart';
import 'cover.dart';
import 'pager.dart';

/// A magazine about Simple Animations: a cover, followed by one page per story.
class const Magazine({required final VoidCallback onReplayIntro, super.key})
    extends StatefulWidget {
  @override
  State<Magazine> createState() => _MagazineState();
}

class _MagazineState extends State<Magazine> {
  // Keep the page widgets, so that turning a page does not rebuild their animations
  late final _pages = [
    MagazinePage(
      title: 'Cover',
      color: brandDark,
      child: Cover(onReplayIntro: () => widget.onReplayIntro()),
    ),
    for (final story in stories)
      MagazinePage(title: story.title, color: story.color, child: story.page),
  ];

  @override
  Widget build(BuildContext context) => Pager(pages: _pages);
}
