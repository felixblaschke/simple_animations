import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../brand.dart';
import '../../magazine/story_layout.dart';
import 'control_demo.dart';

/// Story about [Control]: the reader is the DJ.
class ControlStory extends StatefulWidget {
  const ControlStory({super.key});

  static const title = 'Be the DJ';
  static const color = brandYellow;

  @override
  State<ControlStory> createState() => _ControlStoryState();
}

class _ControlStoryState extends State<ControlStory> {
  var _control = Control.loop;

  @override
  Widget build(BuildContext context) {
    return StoryLayout(
      color: ControlStory.color,
      topic: 'CustomAnimationBuilder',
      title: ControlStory.title,
      text:
          'An animation is like a record: you decide how it plays. '
          'Pass a Control and change it whenever you like.',
      stage: ControlDemo(control: _control),
      sourceAsset: 'lib/stories/control/control_demo.dart',
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final control in Control.values)
                _Pad(
                  label: control.name,
                  isSelected: control == _control,
                  onTap: () => setState(() => _control = control),
                ),
            ],
          ),
          Text(
            _control.explanation,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

extension on Control {
  String get explanation => switch (this) {
    Control.stop => 'Freezes at the current position.',
    Control.play => 'Plays from the current position to the end.',
    Control.playReverse => 'Plays from the current position to the start.',
    Control.playFromStart => 'Jumps to the start and plays to the end.',
    Control.playReverseFromEnd => 'Jumps to the end and plays to the start.',
    Control.loop => 'Starts over again and again.',
    Control.mirror => 'Goes back and forth, forever.',
  };
}

/// A button that lights up when it is selected.
class _Pad extends StatelessWidget {
  const _Pad({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  static final _background = ColorTween(
    begin: brandDark.withValues(alpha: 0.1),
    end: brandDark,
  );
  static final _foreground = ColorTween(begin: brandDark, end: brandYellow);

  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      control: isSelected ? Control.play : Control.playReverse,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) => Material(
        color: _background.transform(value),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              label,
              style: TextStyle(
                height: 1,
                fontWeight: FontWeight.w700,
                color: _foreground.transform(value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
