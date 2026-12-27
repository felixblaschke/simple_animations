import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import '../stories/stories.dart';
import 'cover_art.dart';
import 'flip_pager.dart';

/// First page of the magazine.
class Cover extends StatelessWidget {
  const Cover({required this.onReplayIntro, super.key});

  final VoidCallback onReplayIntro;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: brandDark,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    'simple animations',
                    style: TextStyle(
                      fontSize: 100,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Expanded(child: CoverArt()),
                const SizedBox(height: 16),
                const _Contents(),
                const SizedBox(height: 8),
                const _FlipHint(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lists all stories in columns.
class _Contents extends StatelessWidget {
  const _Contents();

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
                child: _Teaser(
                  story: story,
                  page: i + 1,
                  showsText: columns == 3 && isTall,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Teaser extends StatelessWidget {
  const _Teaser({
    required this.story,
    required this.page,
    required this.showsText,
  });

  final Story story;
  final int page;
  final bool showsText;

  @override
  Widget build(BuildContext context) {
    // Dark stories would be invisible on the cover
    final color = story.color == brandDark ? Colors.white : story.color;

    return InkWell(
      onTap: () => FlipPager.of(context).flipTo(page),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          spacing: 12,
          children: [
            Text(
              '$page',
              style: TextStyle(
                fontSize: 36,
                height: 1,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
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

/// Nudges the reader to flip the page.
class _FlipHint extends StatelessWidget {
  const _FlipHint();

  @override
  Widget build(BuildContext context) {
    return MirrorAnimationBuilder<double>(
      tween: Tween(begin: 4.0, end: -4.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, value, child) =>
          Transform.translate(offset: Offset(0, value), child: child),
      child: const Icon(
        Icons.keyboard_arrow_up,
        size: 32,
        color: Colors.white,
        semanticLabel: 'Swipe up to flip the page',
      ),
    );
  }
}
