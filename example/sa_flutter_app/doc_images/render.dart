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
import 'package:sa_flutter_app/doc/many_values/curves.dart' as curves;
import 'package:sa_flutter_app/doc/many_values/one_scene.dart' as one_scene;
import 'package:sa_flutter_app/doc/many_values/overlapping_scenes.dart'
    as overlapping_scenes;
import 'package:sa_flutter_app/doc/many_values/two_scenes.dart' as two_scenes;
import 'package:sa_flutter_app/doc/independent_animations/breathing_square.dart';
import 'package:sa_flutter_app/doc/independent_animations/jumping_square.dart';
import 'package:sa_flutter_app/doc/natural_movement/moving_square.dart';
import 'package:sa_flutter_app/doc/natural_movement/staggered_squares.dart';
import 'package:sa_flutter_app/doc/playback/finishing_square.dart';
import 'package:sa_flutter_app/doc/playback/half_way_square.dart';
import 'package:sa_flutter_app/doc/playback/pulsing_square.dart';
import 'package:sa_flutter_app/doc/playback/tappable_square.dart';
import 'package:sa_flutter_app/readme/developer_tools.dart';
import 'package:sa_flutter_app/stories/animation_mixin/creature_demo.dart';
import 'package:sa_flutter_app/stories/builders/builders_demo.dart';
import 'package:sa_flutter_app/stories/movie_tween/rocket_demo.dart';

import 'capture.dart';
import 'developer_tools_scripts.dart';
import 'first_animation_scenes.dart';
import 'independent_animations_scenes.dart';
import 'many_values_scenes.dart';
import 'natural_movement_scenes.dart';
import 'playback_scenes.dart';
import 'polish_scenes.dart';
import 'scene_kit.dart';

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
    size: toolsSize,
    skip: toolsSkip,
    length: const Duration(milliseconds: 11500),
    script: [...pauseSteps, ...scrubSteps, ...slowMotionSteps(from: 6.4)],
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

  // Natural movement
  capture(
    'natural_linear',
    const CurveRaceScene({
      'linear': Curves.linear,
      'easeInOut': Curves.easeInOut,
    }),
    size: const Size(640, 160),
    length: CurveRaceScene.length,
  );
  capture(
    'natural_graph',
    const CurveGraphScene(),
    length: CurveGraphScene.length,
  );
  capture(
    'natural_result',
    const MovingSquare(),
    size: const Size(640, 160),
    length: const Duration(seconds: 3),
  );
  capture(
    'natural_curves',
    const CurveRaceScene({
      'easeIn': Curves.easeIn,
      'easeOut': Curves.easeOut,
      'easeInOut': Curves.easeInOut,
      'easeOutBack': Curves.easeOutBack,
      'bounceOut': Curves.bounceOut,
      'elasticOut': Curves.elasticOut,
    }),
    size: const Size(640, 310),
    length: CurveRaceScene.length,
  );
  capture(
    'natural_delay',
    const StaggeredSquares(),
    size: const Size(640, 160),
    length: const Duration(milliseconds: 2500),
  );
  capture('natural_child', const ChildScene(), length: ChildScene.length);

  // Playback
  capture(
    'playback_pulse',
    const PulsingSquare(),
    size: const Size(640, 200),
    length: const Duration(milliseconds: 3200),
  );
  capture(
    'playback_tap',
    const TappableSquare(),
    length: const Duration(milliseconds: 6800),
    script: tapSteps,
  );
  capture(
    'playback_controls',
    const ControlScene(),
    size: const Size(640, 350),
    length: ControlScene.length,
  );
  capture(
    'playback_start_position',
    const PairScene(
      left: ('startPosition: 0.0', GrowingSquare()),
      right: ('startPosition: 0.5', HalfWaySquare()),
    ),
    length: const Duration(seconds: 3),
  );
  capture(
    'playback_completed',
    const FinishingSquare(),
    length: const Duration(milliseconds: 3500),
  );

  // Many values
  capture(
    'movie_one_scene',
    TimelineScene(one_scene.movie, tracks: const [sizeTrack, colorTrack]),
    size: const Size(640, 220),
    length: TimelineScene.length,
  );
  capture(
    'movie_two_scenes',
    TimelineScene(
      two_scenes.movie,
      tracks: const [sizeTrack, colorTrack, angleTrack],
    ),
    size: const Size(640, 220),
    length: TimelineScene.length,
  );
  capture(
    'movie_overlapping_scenes',
    TimelineScene(
      overlapping_scenes.movie,
      tracks: const [sizeTrack, colorTrack, earlyAngleTrack],
    ),
    size: const Size(640, 220),
    length: TimelineScene.length,
  );
  capture(
    'movie_curves',
    TimelineScene(
      curves.movie,
      tracks: const [sizeTrack, colorTrack, angleTrack],
    ),
    size: const Size(640, 220),
    length: TimelineScene.length,
  );

  // Independent animations
  capture(
    'independent_controller',
    const ControllerScene(),
    size: const Size(640, 200),
    length: ControllerScene.length,
  );
  capture(
    'independent_breathing',
    const BreathingSquare(),
    size: const Size(640, 200),
    length: const Duration(seconds: 4),
  );
  capture(
    'independent_rhythms',
    const RhythmScene(),
    size: const Size(640, 200),
    length: RhythmScene.length,
  );
  capture(
    'independent_jump',
    const JumpingSquare(),
    length: const Duration(seconds: 4),
    script: jumpSteps,
  );

  // Polish
  capture(
    'polish_scrub',
    const DebuggedSquare(),
    size: toolsSize,
    skip: toolsSkip,
    length: const Duration(milliseconds: 7000),
    script: [...pauseSteps, ...scrubSteps],
  );
  capture(
    'polish_slow_motion',
    const DebuggedSquare(),
    size: toolsSize,
    skip: toolsSkip,
    length: const Duration(seconds: 7),
    script: slowDownSteps,
  );
  capture(
    'polish_range',
    const DebuggedSquare(),
    size: toolsSize,
    skip: toolsSkip,
    length: const Duration(seconds: 9),
    script: rangeSteps,
  );
  capture('polish_key', const KeyScene(), length: KeyScene.length);
  capture(
    'polish_frame_rate',
    const FrameRateScene(),
    length: FrameRateScene.length,
  );
}
