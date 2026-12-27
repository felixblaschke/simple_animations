import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import '../../intro/intro_movie.dart';
import '../../intro/intro_scene.dart';

/// The intro of this app, ready to be taken apart.
class DeveloperToolsDemo extends StatelessWidget {
  const DeveloperToolsDemo({super.key});

  static final script = IntroMovie();

  @override
  Widget build(BuildContext context) {
    // 1. Wrap your animation with the developer tools
    return AnimationDeveloperTools(
      position: AnimationDeveloperToolsPosition.bottom,
      child: PlayAnimationBuilder<Movie>(
        developerMode: true, // 2. Connect the animation to the tools
        tween: script.tween,
        duration: script.tween.duration,
        builder: (context, movie, _) {
          return IntroScene(script: script, movie: movie);
        },
      ),
    );
  }
}
