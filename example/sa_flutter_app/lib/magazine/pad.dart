import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

/// A button that lights up when it is selected.
class const Pad({
  required final String label,
  required final bool isSelected,
  required final VoidCallback onTap,

  /// Builds an optional icon in the color of the label.
  final Widget Function(Color color)? icon,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return CustomAnimationBuilder<double>(
      control: isSelected ? .play : .playReverse,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, _) {
        final foreground = Color.lerp(colors.onSurface, colors.surface, value)!;

        return Material(
          color: colors.onSurface.withValues(alpha: 0.12 + 0.88 * value),
          borderRadius: .circular(10),
          child: InkWell(
            borderRadius: .circular(10),
            onTap: onTap,
            child: Padding(
              padding: const .symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisSize: .min,
                spacing: 8,
                children: [
                  ?icon?.call(foreground),
                  Text(
                    label,
                    style: TextStyle(
                      height: 1,
                      fontWeight: .w700,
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
class const PadGroup({
  required final String caption,
  required final List<Pad> pads,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      spacing: 6,
      children: [
        Text(caption, style: const TextStyle(fontWeight: .w600)),
        Wrap(spacing: 8, runSpacing: 8, children: pads),
      ],
    );
  }
}
