// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

import 'support.dart';

final tween = Tween(begin: 0.0, end: 1.0);
const defaultDuration = Duration(seconds: 10);

Widget playAnimation({Duration duration = defaultDuration}) =>
    PlayAnimationBuilder(
      tween: tween,
      duration: duration,
      developerMode: true,
      builder: showValue,
    );

final animations = <String, Widget Function()>{
  'PlayAnimationBuilder': playAnimation,
  'LoopAnimationBuilder': () => LoopAnimationBuilder(
    tween: tween,
    duration: defaultDuration,
    developerMode: true,
    builder: showValue,
  ),
  'MirrorAnimationBuilder': () => MirrorAnimationBuilder(
    tween: tween,
    duration: defaultDuration,
    developerMode: true,
    builder: showValue,
  ),
  'CustomAnimationBuilder ignoring control and delay': () =>
      CustomAnimationBuilder(
        tween: tween,
        duration: defaultDuration,
        control: Control.stop,
        delay: const Duration(seconds: 30),
        developerMode: true,
        builder: showValue,
      ),
  'AnimationMixin': () {
    late AnimationController controller;
    return MixinWidget(
      init: (state) {
        controller = state.controller..duration = defaultDuration;
        state.enableDeveloperMode(controller);
      },
      value: () => controller.value,
    );
  },
};

void main() {
  Widget app(
    Widget child, {
    AnimationDeveloperToolsPosition position =
        AnimationDeveloperToolsPosition.top,
  }) => MaterialApp(
    home: AnimationDeveloperTools(position: position, child: child),
  );

  final waiting = find.text('Waiting for widget to enable Developer Mode...');

  /// The developer tools take over shortly after the animation was created.
  Future<void> open(WidgetTester tester, Widget app) async {
    await tester.pumpWidget(app);
    await tester.pump(ms(100));
  }

  Future<void> tapButton(
    WidgetTester tester,
    IconData icon, [
    int i = 0,
  ]) async {
    await tester.tap(find.byIcon(icon).at(i));
    await tester.pump();
  }

  /// Taps on the slider at the given [position] between 0.0 and 1.0.
  Future<void> scrubTo(WidgetTester tester, double position) async {
    const padding = 24;
    final slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(
      Offset(
        slider.left + padding + position * (slider.width - 2 * padding),
        slider.center.dy,
      ),
    );
    await tester.pump();
  }

  for (final MapEntry(key: name, value: animation) in animations.entries) {
    testWidgets('take over and always loop: $name', (tester) async {
      await open(tester, app(animation()));
      expect(find.byType(Slider), findsOneWidget);

      await tester.pump(oneSecond * 9);
      expect(shownValue(tester), isAbout(0.9));

      await tester.pump(oneSecond * 2);
      expect(shownValue(tester), isAbout(0.1));
    });
  }

  testWidgets('pause and resume the animation', (tester) async {
    await open(tester, app(playAnimation()));
    await tester.pump(oneSecond * 3);

    await tapButton(tester, Icons.play_arrow);
    await tester.pump(oneSecond);
    expect(shownValue(tester), isAbout(0.3));
    expect(find.text('3000 ms'), findsOneWidget);

    await tapButton(tester, Icons.play_arrow);
    await tester.pump(oneSecond);
    expect(shownValue(tester), isAbout(0.4));
  });

  testWidgets('keep the animation paused when it rebuilds', (tester) async {
    await open(tester, app(playAnimation()));
    await tester.pump(oneSecond * 3);
    await tapButton(tester, Icons.play_arrow);

    await tester.pumpWidget(app(playAnimation()));
    await tester.pump(ms(90));
    expect(shownValue(tester), isAbout(0.3));
    await tester.pump(oneSecond);
    expect(shownValue(tester), isAbout(0.3));
  });

  testWidgets('scrub through the paused animation', (tester) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.play_arrow);

    await scrubTo(tester, 0.7);
    await tester.pump(oneSecond);
    expect(shownValue(tester), closeTo(0.7, 0.01));

    await scrubTo(tester, 0.2);
    await tester.pump(oneSecond);
    expect(shownValue(tester), closeTo(0.2, 0.01));
  });

  testWidgets('slow down and speed up the animation', (tester) async {
    await open(tester, app(playAnimation()));

    await tapButton(tester, Icons.fast_rewind);
    expect(find.text('1/2x'), findsOneWidget);
    await tester.pump(oneSecond * 2);
    expect(shownValue(tester), isAbout(0.1));

    await tapButton(tester, Icons.fast_forward);
    await tapButton(tester, Icons.fast_forward);
    expect(find.text('2x'), findsOneWidget);
    await tester.pump(oneSecond * 2);
    expect(shownValue(tester), isAbout(0.5));
  });

  testWidgets('repeat only an interval of the animation', (tester) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.play_arrow);
    await scrubTo(tester, 0.4);
    await tapButton(tester, Icons.keyboard_tab);
    await scrubTo(tester, 0.6);
    await tapButton(tester, Icons.keyboard_tab, 1);
    await tapButton(tester, Icons.play_arrow);

    final values = <double>[];
    for (var i = 0; i < 50; i++) {
      await tester.pump(ms(100));
      values.add(shownValue(tester));
    }
    expect(values, everyElement(inInclusiveRange(0.39, 0.61)));
    expect(values, contains(lessThan(0.42)));
    expect(values, contains(greaterThan(0.58)));

    // The interval does not change the speed.
    values.retainWhere((value) => value > 0.45 && value < 0.55);
    expect(values[1] - values[0], isAbout(0.01));
  });

  testWidgets('accept the interval in any order and switch it off', (
    tester,
  ) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.play_arrow);
    await scrubTo(tester, 0.6);
    await tapButton(tester, Icons.keyboard_tab);
    await scrubTo(tester, 0.4);
    await tapButton(tester, Icons.keyboard_tab, 1);
    await tapButton(tester, Icons.play_arrow);

    Future<List<double>> watch() async {
      final values = <double>[];
      for (var i = 0; i < 110; i++) {
        await tester.pump(ms(100));
        values.add(shownValue(tester));
      }
      return values;
    }

    expect(await watch(), everyElement(inInclusiveRange(0.39, 0.61)));

    await tapButton(tester, Icons.keyboard_tab);
    await tapButton(tester, Icons.keyboard_tab, 1);
    final values = await watch();
    expect(values, contains(lessThan(0.05)));
    expect(values, contains(greaterThan(0.95)));
  });

  testWidgets('switch off an interval without a length', (tester) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.play_arrow);
    await scrubTo(tester, 0.5);
    await tapButton(tester, Icons.keyboard_tab);
    await tapButton(tester, Icons.keyboard_tab, 1);
    await tapButton(tester, Icons.play_arrow);

    await tester.pump(oneSecond * 4);
    expect(shownValue(tester), closeTo(0.9, 0.01));
    await tester.pump(oneSecond * 2);
    expect(shownValue(tester), closeTo(0.1, 0.01));
  });

  testWidgets('keep the speed when the developer mode is enabled again', (
    tester,
  ) async {
    late AnimationController controller;
    late AnimationMixin<MixinWidget> state;
    await open(
      tester,
      app(
        MixinWidget(
          init: (mixin) {
            state = mixin;
            controller = state.controller..duration = defaultDuration;
            state.enableDeveloperMode(controller);
          },
          value: () => controller.value,
        ),
      ),
    );
    await tapButton(tester, Icons.fast_rewind);

    for (var i = 0; i < 3; i++) {
      state.enableDeveloperMode(controller);
      await tester.pump(ms(100));
    }
    final value = shownValue(tester);
    await tester.pump(oneSecond);
    expect(find.text('1/2x'), findsOneWidget);
    expect(shownValue(tester) - value, isAbout(0.05));
  });

  testWidgets('wait for an animation', (tester) async {
    await open(tester, app(const SizedBox()));
    expect(waiting, findsOneWidget);
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('release a removed animation and connect to the next one', (
    tester,
  ) async {
    for (final animation in animations.values) {
      await open(tester, app(animation()));
      expect(find.byType(Slider), findsOneWidget);

      await tester.pumpWidget(app(const SizedBox()));
      await tester.pump();
      expect(waiting, findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    }
  });

  testWidgets('connect to an animation that replaces another one', (
    tester,
  ) async {
    await open(tester, app(playAnimation()));
    await tester.pump(oneSecond * 5);

    await open(
      tester,
      app(KeyedSubtree(key: UniqueKey(), child: playAnimation())),
    );
    expect(waiting, findsNothing);
    await tester.pump(oneSecond);
    expect(shownValue(tester), isAbout(0.1));

    await tapButton(tester, Icons.play_arrow);
    await tester.pump(oneSecond);
    expect(shownValue(tester), isAbout(0.1));
  });

  testWidgets('can be removed right after creation', (tester) async {
    await tester.pumpWidget(app(playAnimation()));
    await tester.pump(ms(50));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(ms(100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fit into narrow spaces', (tester) async {
    await open(
      tester,
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 250,
            child: AnimationDeveloperTools(child: playAnimation()),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    final tools = tester.getRect(find.byType(AnimationDeveloperTools));
    final firstButton = tester.getRect(find.byIcon(Icons.play_arrow));
    final lastButton = tester.getRect(find.byIcon(Icons.keyboard_tab).last);
    expect(firstButton.left, greaterThanOrEqualTo(tools.left));
    expect(lastButton.right, lessThanOrEqualTo(tools.right));

    await tapButton(tester, Icons.fast_rewind);
    expect(find.text('1/2x'), findsOneWidget);
  });

  testWidgets('work in apps that do not use material_ui', (tester) async {
    await open(
      tester,
      legacy.MaterialApp(
        home: legacy.Scaffold(
          body: AnimationDeveloperTools(child: playAnimation()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('can be placed at the top, the bottom or hidden', (tester) async {
    await open(tester, app(playAnimation()));
    final center = tester.getCenter(find.byType(AnimationDeveloperTools)).dy;
    expect(tester.getCenter(find.byType(Slider)).dy, lessThan(center));

    await open(
      tester,
      app(playAnimation(), position: AnimationDeveloperToolsPosition.bottom),
    );
    expect(tester.getCenter(find.byType(Slider)).dy, greaterThan(center));

    await open(
      tester,
      app(playAnimation(), position: AnimationDeveloperToolsPosition.hidden),
    );
    expect(find.byType(Slider), findsNothing);
    expect(waiting, findsNothing);
    expect(find.byType(AnimatedValue), findsOneWidget);
  });

  testWidgets('are connected if they are the closest ones', (tester) async {
    await open(tester, app(AnimationDeveloperTools(child: playAnimation())));

    expect(find.byType(Slider), findsOneWidget);
    expect(waiting, findsOneWidget);
  });

  testWidgets('are required for the developer mode', (tester) async {
    await tester.pumpWidget(MaterialApp(home: playAnimation()));
    expect(
      tester.takeException(),
      isAssertionError.having(
        (error) => error.message,
        'message',
        contains('Please place an AnimationDeveloperTools widget'),
      ),
    );
  });

  testWidgets('keep the speed after a hot reload', (tester) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.fast_rewind);

    await open(tester, app(playAnimation()));
    final value = shownValue(tester);
    await tester.pump(oneSecond);
    expect(find.text('1/2x'), findsOneWidget);
    expect(shownValue(tester) - value, isAbout(0.05));
  });

  testWidgets('adopt a duration that was edited with hot reload', (
    tester,
  ) async {
    await open(tester, app(playAnimation()));
    await tapButton(tester, Icons.fast_rewind);

    // Several rebuilds must not slow it down further.
    for (var i = 0; i < 3; i++) {
      await open(tester, app(playAnimation(duration: oneSecond * 4)));
    }
    expect(find.text('1/2x'), findsOneWidget);
    final value = shownValue(tester);
    await tester.pump(oneSecond);
    expect(shownValue(tester) - value, isAbout(1 / 8));
  });
}
