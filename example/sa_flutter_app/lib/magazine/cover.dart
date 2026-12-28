import 'package:material_ui/material_ui.dart';

import '../brand.dart';
import '../stories/stories.dart';
import 'appear.dart';
import 'cover_art.dart';
import 'pager.dart';

/// First page of the magazine.
class const Cover({required final VoidCallback onReplayIntro, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: brandDark,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: SafeArea(
          child: Padding(
            padding: const .fromLTRB(24, 16, 24, 12),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('The magazine you can play with'),
                    ),
                    IconButton(
                      tooltip: 'Replay intro',
                      color: Colors.white,
                      icon: const Icon(Icons.replay),
                      onPressed: onReplayIntro,
                    ),
                  ],
                ),
                const FittedBox(
                  child: Text(
                    'Simple Animations',
                    style: TextStyle(
                      fontSize: 100,
                      height: 1.1,
                      fontWeight: .w900,
                      letterSpacing: -3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Expanded(child: CoverArt()),
                const SizedBox(height: 16),
                const _Contents(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lists all stories in columns.
class const _Contents() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isTall = MediaQuery.sizeOf(context).height > 500;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 650 ? 3 : 2;
        return Wrap(
          children: [
            for (final (i, story) in stories.indexed)
              SizedBox(
                width: constraints.maxWidth / columns,
                // One after another, as soon as the intro is almost gone
                child: Appear(
                  delay: Duration(milliseconds: 300 + 80 * i),
                  child: _Teaser(
                    story: story,
                    page: i + 1,
                    showsText: columns == 3 && isTall,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class const _Teaser({
  required final Story story,
  required final int page,
  required final bool showsText,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Dark stories would be invisible on the cover
    final color = story.color == brandDark ? Colors.white : story.color;

    return InkWell(
      onTap: () => Pager.of(context).openPage(page),
      child: Padding(
        padding: const .symmetric(vertical: 6),
        child: Row(
          spacing: 12,
          children: [
            Text(
              '$page',
              style: TextStyle(
                fontSize: 36,
                height: 1,
                fontWeight: .w900,
                color: color,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    story.title,
                    style: const TextStyle(fontSize: 16, fontWeight: .w800),
                  ),
                  if (showsText) Text(story.teaser),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
