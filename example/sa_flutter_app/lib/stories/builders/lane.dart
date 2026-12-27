import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// A track with a [label], on which the [child] can move.
class Lane extends StatelessWidget {
  const Lane({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: brandDark, width: 6)),
        ),
        child: Stack(
          children: [
            Center(
              child: FittedBox(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 90,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: brandDark.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
            Positioned.fill(bottom: 6, child: child),
          ],
        ),
      ),
    );
  }
}

class RollingSquare extends StatelessWidget {
  const RollingSquare({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(12),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        color: brandDark,
        borderRadius: BorderRadius.circular(12),
      ),
      // makes the rotation visible
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: brandYellow,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}
