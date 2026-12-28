import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

/// Fades the [child] in while it moves up a bit. Use a new key to repeat it.
class const Appear({
  required final Widget child,
  final Duration delay = .zero,
  super.key,
}) extends StatelessWidget {
  static final _movie = MovieTween()
    ..scene(duration: const Duration(milliseconds: 350), curve: Curves.easeOut)
        .tween('opacity', Tween(begin: 0.0, end: 1.0))
        .tween('offset', Tween(begin: const Offset(0, 10), end: Offset.zero));

  @override
  Widget build(BuildContext context) {
    // A page that slides in should not be empty, so it starts at the end
    final isSlidingIn = !TickerMode.valuesOf(context).enabled;
    final skips = isSlidingIn || MediaQuery.disableAnimationsOf(context);

    return CustomAnimationBuilder<Movie>(
      startPosition: skips ? 1 : 0,
      delay: delay,
      tween: _movie,
      duration: _movie.duration,
      builder: (context, movie, child) => Opacity(
        opacity: movie.get('opacity'),
        child: Transform.translate(offset: movie.get('offset'), child: child),
      ),
      child: child,
    );
  }
}
