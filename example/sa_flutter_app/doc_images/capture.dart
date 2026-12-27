import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sa_flutter_app/brand.dart';

import 'cursor.dart';

/// Frames per second of all images. GIFs only support steps of 10 ms, so this
/// one is exact.
const framesPerSecond = 25;

const _frame = Duration(milliseconds: 1000 ~/ framesPerSecond);

/// Directory for the rendered frames, set by `tool/update_doc_images.dart`.
final _outputPath = Platform.environment['DOC_IMAGES_OUTPUT']!;

/// Renders the [scene] frame by frame into a directory called [name].
///
/// The clock is simulated. That is why the result does not depend on the speed
/// of the computer and is always the same.
///
/// Omit the [length] for a scene that does not move. Use [skip] to leave out the
/// beginning of a scene. The [script] lets a mouse cursor use the scene.
void capture(
  String name,
  Widget scene, {
  Size size = const Size(640, 260),
  Color background = brandDark,
  Duration length = Duration.zero,
  Duration skip = Duration.zero,
  List<CursorStep> script = const [],
}) {
  testWidgets(name, (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    final cursor = Cursor(tester, script);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: background,
            body: Center(child: scene),
          ),
          builder: (context, child) =>
              script.isEmpty ? child! : CursorLayer(cursor, child: child!),
        ),
      ),
    );
    await tester.pump();
    for (var time = Duration.zero; time < skip; time += _frame) {
      await tester.pump(_frame);
    }

    final directory = Directory('$_outputPath/$name')
      ..createSync(recursive: true);
    final frames = length.inMilliseconds * framesPerSecond ~/ 1000;
    for (var frame = 0; frame == 0 || frame < frames; frame++) {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('${directory.path}/${'$frame'.padLeft(4, '0')}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
        image.dispose();
      });
      await cursor.moveTo(frame / framesPerSecond);
      await tester.pump(_frame);
    }

    // Stops all animations
    await tester.pumpWidget(const SizedBox());
  });
}

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Bold', 'Black']) {
    roboto.addFont(rootBundle.load('fonts/Roboto-$weight.ttf'));
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await Future.wait([roboto.load(), icons.load()]);
}
