import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_animations/simple_animations.dart';

import 'support.dart';

/// Tweens from 0.0 to 100.0.
final toHundred = Tween(begin: 0.0, end: 100.0);

/// Tweens from 100.0 to 200.0.
final toTwoHundred = Tween(begin: 100.0, end: 200.0);

void main() {
  /// Returns the value of [property] after [milliseconds].
  double valueAt(MovieTween movie, int milliseconds, [Object property = 'x']) =>
      movie
          .transform(milliseconds / movie.duration.inMilliseconds)
          .get<double>(property);

  group('Animate properties', () {
    testWidgets('of any type at once with an animation builder', (
      tester,
    ) async {
      final color = ColorTween(
        begin: const Color(0xFF000000),
        end: const Color(0xFFFFFFFF),
      );
      final movie = MovieTween()
        ..scene(duration: oneSecond)
            .tween('width', toHundred)
            .tween('height', Tween(begin: 300.0, end: 200.0))
            .tween('color', color);

      late Movie value;
      await tester.pumpWidget(
        PlayAnimationBuilder<Movie>(
          tween: movie,
          duration: movie.duration,
          builder: (context, movie, child) {
            value = movie;
            return const SizedBox();
          },
        ),
      );
      await tester.pump(ms(500));

      expect(value.get<double>('width'), isAbout(50));
      expect(value.get<double>('height'), isAbout(250));
      expect(value.get<Color?>('color'), color.transform(0.5));
    });

    test('with type-safe properties', () {
      final width = MovieTweenProperty<double>();
      final height = MovieTweenProperty<double>();
      final movie = MovieTween()
        ..tween(width, toHundred, duration: oneSecond)
        ..tween(height, toTwoHundred, duration: oneSecond);

      final value = movie.transform(0.5);
      final double currentWidth = width.from(value);
      expect(currentWidth, isAbout(50));
      expect(height.from(value), isAbout(150));
    });

    test('and read them from a manually created movie', () {
      final width = MovieTweenProperty<double>();
      expect(width.from(Movie(map: {width: 42.0})), 42.0);
    });

    test('and fail for a property that was never tweened', () {
      final movie = MovieTween()..tween('x', toHundred, duration: oneSecond);
      expect(() => movie.transform(0.5).get<double>('y'), throwsAssertionError);
    });

    test('with an individual timing inside of the scene', () {
      final movie = MovieTween()
        ..scene(duration: oneSecond)
            .tween('x', toHundred, shiftBegin: ms(200), shiftEnd: -ms(200))
            .tween('y', toHundred);

      expect(movie.duration, oneSecond);
      expect(valueAt(movie, 200), isAbout(0));
      expect(valueAt(movie, 500), isAbout(50));
      expect(valueAt(movie, 800), isAbout(100));
      expect(valueAt(movie, 200, 'y'), isAbout(20));
    });

    test('but not before the movie starts', () {
      final scene = MovieTween().scene(duration: oneSecond);
      expect(
        () => scene.tween('x', toHundred, shiftBegin: -ms(1)),
        throwsAssertionError,
      );
    });
  });

  group('Place scenes', () {
    test('by providing two of begin, duration and end', () {
      final movie = MovieTween();
      final scenes = [
        movie.scene(duration: ms(1500)),
        movie.scene(begin: ms(200), duration: ms(700)),
        movie.scene(begin: ms(700), end: ms(1400)),
        movie.scene(duration: ms(600), end: ms(1600)),
      ];

      expect(
        [for (final scene in scenes) (scene.begin, scene.duration)],
        [
          (ms(0), ms(1500)),
          (ms(200), ms(700)),
          (ms(700), ms(700)),
          (ms(1000), ms(600)),
        ],
      );
      expect(movie.duration, ms(1600));
    });

    test('and fail for an incomplete or contradictory time span', () {
      final movie = MovieTween();
      expect(() => movie.scene(), throwsAssertionError);
      expect(() => movie.scene(begin: oneSecond), throwsAssertionError);
      expect(() => movie.scene(end: oneSecond), throwsAssertionError);
      expect(
        () => movie.scene(begin: ms(0), duration: ms(1), end: ms(1)),
        throwsAssertionError,
      );
      expect(() => movie.scene(begin: ms(2), end: ms(1)), throwsAssertionError);
      expect(
        () => movie.scene(duration: ms(2), end: ms(1)),
        throwsAssertionError,
      );
    });

    test('one after another', () {
      final movie = MovieTween();
      movie
          .tween('x', toHundred, duration: ms(700))
          .thenTween('x', toTwoHundred, duration: ms(500));

      expect(movie.duration, ms(1200));
      expect(valueAt(movie, 350), isAbout(50));
      expect(valueAt(movie, 700), isAbout(100));
      expect(valueAt(movie, 950), isAbout(150));
      expect(valueAt(movie, 1200), isAbout(200));
    });

    test('with a pause in between', () {
      final viaThenFor = MovieTween();
      viaThenFor
          .tween('x', toHundred, duration: oneSecond)
          .thenFor(delay: oneSecond, duration: oneSecond)
          .tween('x', toTwoHundred);
      final viaThenTween = MovieTween();
      viaThenTween
          .tween('x', toHundred, duration: oneSecond)
          .thenTween('x', toTwoHundred, delay: oneSecond, duration: oneSecond);

      for (final movie in [viaThenFor, viaThenTween]) {
        expect(movie.duration, oneSecond * 3);
        expect(valueAt(movie, 1500), isAbout(100));
        expect(valueAt(movie, 2500), isAbout(150));
      }
    });

    test('so that they overlap', () {
      final movie = MovieTween();
      movie
          .tween('x', toHundred, duration: oneSecond)
          .thenTween('y', toHundred, delay: -ms(500), duration: oneSecond);

      expect(movie.duration, ms(1500));
      expect(valueAt(movie, 750), isAbout(75));
      expect(valueAt(movie, 750, 'y'), isAbout(25));
    });

    test('and extend the movie with an empty scene', () {
      final movie = MovieTween();
      movie
          .tween('x', toHundred, duration: oneSecond)
          .thenFor(duration: oneSecond);

      expect(movie.duration, oneSecond * 2);
      expect(valueAt(movie, 500), isAbout(50));
      expect(valueAt(movie, 1500), isAbout(100));
    });

    test('without a duration to change a value instantly', () {
      final movie = MovieTween()
        ..tween('x', toHundred, begin: oneSecond, duration: Duration.zero)
        ..scene(duration: oneSecond * 2);

      expect(valueAt(movie, 500), isAbout(0));
      expect(valueAt(movie, 1000), isAbout(100));
      expect(valueAt(movie, 1500), isAbout(100));
    });
  });

  group('Fill the gaps', () {
    final movie = MovieTween()
      ..tween('x', toHundred, begin: oneSecond, duration: oneSecond)
      ..tween(
        'x',
        Tween(begin: 500.0, end: 600.0),
        begin: oneSecond * 3,
        duration: oneSecond,
      )
      ..tween('y', toTwoHundred, begin: oneSecond * 4, duration: oneSecond);

    test('with the first value before the first scene', () {
      expect(valueAt(movie, 0), isAbout(0));
      expect(valueAt(movie, 900), isAbout(0));
      expect(valueAt(movie, 3900, 'y'), isAbout(100));
    });

    test('with the previous value between two scenes', () {
      expect(valueAt(movie, 2500), isAbout(100));
    });

    test('with the last value after the last scene', () {
      expect(valueAt(movie, 4500), isAbout(600));
      expect(valueAt(movie, 5000), isAbout(600));
    });

    test('and let the earlier scene win while scenes overlap', () {
      final first = MovieTween()
        ..tween('x', toHundred, duration: oneSecond * 2)
        ..tween('x', toTwoHundred, begin: oneSecond, duration: oneSecond * 2);
      final lateDefinition = MovieTween()
        ..tween('x', toTwoHundred, begin: oneSecond, duration: oneSecond * 2)
        ..tween('x', toHundred, duration: oneSecond * 2);

      for (final movie in [first, lateDefinition]) {
        expect(valueAt(movie, 1500), isAbout(75));
        expect(valueAt(movie, 2500), isAbout(175));
      }
    });
  });

  group('Curves', () {
    final easeIn = isAbout(Curves.easeIn.transform(0.5) * 100);
    final easeOut = isAbout(Curves.easeOut.transform(0.5) * 100);
    final bounce = isAbout(Curves.bounceOut.transform(0.5) * 100);

    test('of property, scene and movie are used in this order', () {
      final movie = MovieTween(curve: Curves.easeIn)
        ..scene(duration: oneSecond)
            .tween('movie', toHundred)
            .tween('property', toHundred, curve: Curves.bounceOut)
        ..scene(duration: oneSecond, curve: Curves.easeOut)
            .tween('scene', toHundred)
            .tween('property in scene', toHundred, curve: Curves.bounceOut);

      expect(valueAt(movie, 500, 'movie'), easeIn);
      expect(valueAt(movie, 500, 'property'), bounce);
      expect(valueAt(movie, 500, 'scene'), easeOut);
      expect(valueAt(movie, 500, 'property in scene'), bounce);
    });

    test('are linear by default', () {
      final movie = MovieTween()..tween('x', toHundred, duration: oneSecond);
      expect(valueAt(movie, 250), isAbout(25));
    });

    test('can be set in all shortcuts', () {
      final movie = MovieTween();
      movie
          .tween('x', toHundred, duration: oneSecond, curve: Curves.easeIn)
          .thenTween(
            'y',
            toHundred,
            duration: oneSecond,
            curve: Curves.bounceOut,
            sceneCurve: Curves.easeOut,
          )
          .tween('y2', toHundred)
          .thenFor(duration: oneSecond, curve: Curves.easeIn)
          .tween('z', toHundred);

      expect(valueAt(movie, 500), easeIn);
      expect(valueAt(movie, 1500, 'y'), bounce);
      expect(valueAt(movie, 1500, 'y2'), easeOut);
      expect(valueAt(movie, 2500, 'z'), easeIn);
    });
  });
}
