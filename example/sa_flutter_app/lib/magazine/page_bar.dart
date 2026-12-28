import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../brand.dart';
import 'appear.dart';

/// Lets the reader turn the pages with a click: to the previous page, to the
/// next page or to any other one.
class const PageBar({
  required final List<String> titles,
  required final int currentPage,
  required final Color color,
  required final ValueChanged<int> onOpenPage,
  super.key,
}) extends StatelessWidget {
  static const _height = 48.0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      child: IconTheme.merge(
        data: IconThemeData(color: foregroundOn(color)),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foregroundOn(color), fontWeight: .w700),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: _height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showsTitles = constraints.maxWidth > 700;
                  return Row(
                    children: [
                      Expanded(
                        flex: showsTitles ? 1 : 0,
                        child: Align(
                          alignment: .centerLeft,
                          widthFactor: showsTitles ? null : 1,
                          child: _buildPrevious(showsTitle: showsTitles),
                        ),
                      ),
                      Expanded(
                        flex: showsTitles ? 0 : 1,
                        child: FittedBox(
                          fit: .scaleDown,
                          child: Row(
                            children: [
                              for (final (page, title) in titles.indexed)
                                _Dot(
                                  title: title,
                                  isSelected: page == currentPage,
                                  onTap: () => onOpenPage(page),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: showsTitles ? 1 : 0,
                        child: Align(
                          alignment: .centerRight,
                          widthFactor: showsTitles ? null : 1,
                          child: _buildNext(showsTitle: showsTitles),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrevious({required bool showsTitle}) {
    if (currentPage == 0) return const SizedBox(width: _height);

    final title = titles[currentPage - 1];
    return _TurnButton(
      tooltip: 'Previous page: $title',
      onTap: () => onOpenPage(currentPage - 1),
      children: [
        const Icon(Icons.keyboard_arrow_left),
        if (showsTitle) Appear(key: ValueKey(title), child: Text(title)),
      ],
    );
  }

  Widget _buildNext({required bool showsTitle}) {
    if (currentPage == titles.length - 1) return const SizedBox(width: _height);

    const icon = Icon(Icons.keyboard_arrow_right);
    final title = titles[currentPage + 1];
    return _TurnButton(
      tooltip: 'Next page: $title',
      onTap: () => onOpenPage(currentPage + 1),
      children: [
        if (showsTitle) Appear(key: ValueKey(title), child: Text(title)),
        // Nudges the reader to leave the cover
        currentPage == 0 ? const _Nudge(child: icon) : icon,
      ],
    );
  }
}

class const _TurnButton({
  required final String tooltip,
  required final VoidCallback onTap,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: PageBar._height,
        child: Padding(
          padding: const .symmetric(horizontal: 12),
          child: Row(mainAxisSize: .min, spacing: 8, children: children),
        ),
      ),
    ),
  );
}

class const _Nudge({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MirrorAnimationBuilder<double>(
    tween: Tween(begin: -4.0, end: 4.0),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeInOut,
    builder: (context, value, child) =>
        Transform.translate(offset: Offset(value, 0), child: child),
    child: child,
  );
}

class const _Dot({
  required final String title,
  required final bool isSelected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color!;

    return Tooltip(
      message: title,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: title,
        child: InkResponse(
          onTap: onTap,
          radius: 20,
          child: SizedBox(
            width: 32,
            height: PageBar._height,
            child: CustomAnimationBuilder<double>(
              control: isSelected ? .play : .playReverse,
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 250),
              builder: (context, value, _) => Center(
                child: Container(
                  width: 8 + 12 * value,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.4 + 0.6 * value),
                    borderRadius: .circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
