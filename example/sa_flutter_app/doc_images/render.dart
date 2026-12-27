/// All animated images of the documentation.
///
/// Run `dart run tool/update_doc_images.dart` from the root of the repository
/// to render them.
library;

import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';
import 'package:sa_flutter_app/doc/first_animation/coloring_square.dart';
import 'package:sa_flutter_app/doc/first_animation/growing_square.dart';
import 'package:sa_flutter_app/doc/first_animation/still.dart';
import 'package:sa_flutter_app/doc/first_animation/turning_square.dart';
import 'package:sa_flutter_app/readme/developer_tools.dart';
import 'package:sa_flutter_app/stories/animation_mixin/creature_demo.dart';
import 'package:sa_flutter_app/stories/builders/builders_demo.dart';
import 'package:sa_flutter_app/stories/movie_tween/rocket_demo.dart';

import 'capture.dart';
import 'first_animation_scenes.dart';

const _padding = EdgeInsets.all(20);

void main() {
  // README
  capture(
    'play_loop_mirror',
    const Padding(
      padding: .fromLTRB(20, 0, 20, 20),
      child: BuildersDemo(duration: Duration(seconds: 1)),
    ),
    size: const Size(480, 300),
    background: brandGreen,
    length: const Duration(seconds: 4),
  );
  capture(
    'movie_tween',
    const Padding(padding: _padding, child: RocketDemo()),
    size: const Size(400, 360),
    length: const Duration(seconds: 7),
  );
  capture(
    'animation_mixin',
    const Padding(
      padding: _padding,
      child: CreatureDemo(breathes: true, blinks: true, sways: false),
    ),
    size: const Size(480, 300),
    background: brandPurple,
    length: const Duration(milliseconds: 3200),
  );
  capture(
    'developer_tools',
    const DebuggedSquare(),
    size: const Size(720, 300),
    // The toolbar needs a moment to connect
    skip: const Duration(milliseconds: 160),
    length: const Duration(seconds: 4),
  );

  // Your first animation
  capture('first_still', const StillSquare());
  capture(
    'first_flip_book',
    const FlipBookScene(),
    length: FlipBookScene.length,
  );
  capture('first_tween', const TweenScene(), length: TweenScene.length);
  capture(
    'first_duration',
    const DurationScene(),
    length: DurationScene.length,
  );
  capture('first_builder', const BuilderScene(), length: BuilderScene.length);
  capture(
    'first_result',
    const GrowingSquare(),
    length: const Duration(seconds: 3),
  );
  capture(
    'first_other_values',
    const PairScene(
      left: ('angle', TurningSquare()),
      right: ('color', ColoringSquare()),
    ),
    length: const Duration(seconds: 3),
  );
}
