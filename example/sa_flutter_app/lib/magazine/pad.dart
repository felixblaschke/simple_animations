import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

/// A button that lights up when it is selected.
class Pad extends StatelessWidget {
  const Pad({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// Builds an optional icon in the color of the label.
  final Widget Function(Color color)? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return CustomAnimationBuilder<double>(
      control: isSelected ? Control.play : Control.playReverse,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, _) {
        final foreground = Color.lerp(colors.onSurface, colors.surface, value)!;

        return Material(
          color: colors.onSurface.withValues(alpha: 0.12 + 0.88 * value),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  ?icon?.call(foreground),
                  Text(
                    label,
                    style: TextStyle(
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A row of [Pad]s with a caption.
class PadGroup extends StatelessWidget {
  const PadGroup({required this.caption, required this.pads, super.key});

  final String caption;
  final List<Pad> pads;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(caption, style: const TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, runSpacing: 8, children: pads),
      ],
    );
  }
}
