// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animations/simple_animations.dart';

void main() {
  testWidgets(
    'AnimationDeveloperTools shows waiting state without a controller',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AnimationDeveloperTools(child: SizedBox())),
        ),
      );

      expect(
        find.text('Waiting for widget to enable Developer Mode...'),
        findsOneWidget,
      );
      expect(find.byType(Slider), findsNothing);
    },
  );

  testWidgets('AnimationDeveloperTools controls the connected animation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimationDeveloperTools(
            child: CustomAnimationBuilder<int>(
              developerMode: true,
              duration: const Duration(seconds: 10),
              tween: IntTween(begin: 0, end: 100),
              builder: (context, value, child) => Text('$value'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);
    expect(find.text('0 ms'), findsOneWidget);

    final playValue = sliderValue(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(sliderValue(tester), greaterThan(playValue));

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();

    final pausedValue = sliderValue(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(sliderValue(tester), pausedValue);

    await tester.tap(find.byIcon(Icons.fast_rewind));
    await tester.pump();
    expect(find.text('1/2x'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.fast_forward));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.fast_forward));
    await tester.pump();
    expect(find.text('2x'), findsOneWidget);
  });

  testWidgets('AnimationDeveloperTools works without a material_ui ancestor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      legacy.MaterialApp(
        home: legacy.Scaffold(
          body: AnimationDeveloperTools(
            child: CustomAnimationBuilder<int>(
              developerMode: true,
              duration: const Duration(seconds: 10),
              tween: IntTween(begin: 0, end: 100),
              builder: (context, value, child) => Text('$value'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('AnimationDeveloperTools updates slider bounds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimationDeveloperTools(
            child: CustomAnimationBuilder<double>(
              developerMode: true,
              duration: const Duration(seconds: 10),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) => const SizedBox(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();

    setSliderValue(tester, 0.7);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.keyboard_tab).at(0));
    await tester.pump();

    setSliderValue(tester, 0.3);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.keyboard_tab).at(1));
    await tester.pump();

    expect(toolbarBoundIcon(tester, 0).color, Colors.white);
    expect(toolbarBoundIcon(tester, 1).color, Colors.white);

    setSliderValue(tester, 0.4);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.keyboard_tab).at(0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.keyboard_tab).at(1));
    await tester.pump();

    expect(toolbarBoundIcon(tester, 0).color, Colors.grey);
    expect(toolbarBoundIcon(tester, 1).color, Colors.grey);
  });

  testWidgets('AnimationDeveloperTools hidden position keeps toolbar hidden', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimationDeveloperTools(
            position: AnimationDeveloperToolsPosition.hidden,
            child: CustomAnimationBuilder<int>(
              developerMode: true,
              duration: const Duration(seconds: 1),
              tween: IntTween(begin: 0, end: 100),
              builder: (context, value, child) => Text('$value'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(Slider), findsNothing);
    expect(
      find.text('Waiting for widget to enable Developer Mode...'),
      findsNothing,
    );
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('AnimationDeveloperTools can be removed right after creation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AnimationDeveloperTools(child: TestAnimation())),
    );
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });

  testWidgets('AnimationDeveloperTools releases a removed animation', (
    WidgetTester tester,
  ) async {
    Widget app(Widget child) =>
        MaterialApp(home: AnimationDeveloperTools(child: child));
    final waiting = find.text('Waiting for widget to enable Developer Mode...');

    await tester.pumpWidget(app(const TestAnimation()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Slider), findsOneWidget);

    await tester.pumpWidget(app(const SizedBox()));
    await tester.pump();
    expect(waiting, findsOneWidget);
    expect(find.byType(Slider), findsNothing);

    await tester.pumpWidget(app(const TestAnimation()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Slider), findsOneWidget);

    // Replacing the animation connects the new one.
    await tester.pumpWidget(app(const TestAnimation(key: ValueKey('new'))));
    await tester.pump(const Duration(milliseconds: 100));
    expect(waiting, findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    expect(sliderValue(tester), closeTo(0.5, 0.001));
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('AnimationDeveloperTools releases AnimationMixin controllers', (
    WidgetTester tester,
  ) async {
    Widget app(Widget child) =>
        MaterialApp(home: AnimationDeveloperTools(child: child));

    await tester.pumpWidget(app(const TestMixinAnimation()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Slider), findsOneWidget);

    await tester.pumpWidget(app(const SizedBox()));
    await tester.pump();
    expect(find.byType(Slider), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnimationDeveloperTools toolbar fits into narrow spaces', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 250,
            child: AnimationDeveloperTools(child: TestAnimation()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.fast_rewind));
    await tester.pump();
    expect(find.text('1/2x'), findsOneWidget);
  });

  test('AnimationControllerTransfer only notifies for changed providers', () {
    void provider(AnimationController controller) {}
    void otherProvider(AnimationController controller) {}

    final transfer = AnimationControllerTransfer(
      controllerProvider: provider,
      child: const SizedBox(),
    );

    expect(
      transfer.updateShouldNotify(
        AnimationControllerTransfer(
          controllerProvider: provider,
          child: const SizedBox(),
        ),
      ),
      isFalse,
    );
    expect(
      transfer.updateShouldNotify(
        AnimationControllerTransfer(
          controllerProvider: otherProvider,
          child: const SizedBox(),
        ),
      ),
      isTrue,
    );
  });
}

double sliderValue(WidgetTester tester) {
  return tester.widget<Slider>(find.byType(Slider)).value;
}

void setSliderValue(WidgetTester tester, double value) {
  tester.widget<Slider>(find.byType(Slider)).onChanged!(value);
}

Icon toolbarBoundIcon(WidgetTester tester, int index) {
  return tester.widget<Icon>(find.byIcon(Icons.keyboard_tab).at(index));
}

class TestAnimation extends StatelessWidget {
  const TestAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return PlayAnimationBuilder<double>(
      developerMode: true,
      duration: const Duration(seconds: 1),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) => const SizedBox(),
    );
  }
}

class TestMixinAnimation extends StatefulWidget {
  const TestMixinAnimation({super.key});

  @override
  State<TestMixinAnimation> createState() => _TestMixinAnimationState();
}

class _TestMixinAnimationState extends State<TestMixinAnimation>
    with AnimationMixin {
  @override
  void initState() {
    super.initState();
    enableDeveloperMode(controller);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
