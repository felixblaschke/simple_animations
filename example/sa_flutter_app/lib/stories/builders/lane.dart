import 'package:material_ui/material_ui.dart';

import '../../brand.dart';

/// A track with a [label], on which the [child] can move.
class const Lane({
  required final String label,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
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
                    fontWeight: .w900,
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

class const RollingSquare({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const .all(12),
      alignment: .topLeft,
      decoration: BoxDecoration(color: brandDark, borderRadius: .circular(12)),
      // makes the rotation visible
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: brandYellow,
          borderRadius: .circular(3),
        ),
      ),
    );
  }
}
