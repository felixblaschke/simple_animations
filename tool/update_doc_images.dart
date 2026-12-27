/// Renders the animated images in `doc/images`.
///
/// They show real Flutter widgets. See `example/sa_flutter_app/doc_images` for
/// the scenes. Rendering the same scene twice creates the same file, so only
/// images that really changed show up in Git.
///
/// Needs `ffmpeg`. Run from the project root:
/// `dart run tool/update_doc_images.dart`
///
/// Pass names of images to only render those:
/// `dart run tool/update_doc_images.dart first_tween first_builder`
library;

import 'dart:io';

const _output = 'doc/images';

/// Git keeps every version of an image forever, so they have to stay small.
const _maxBytes = 1000 * 1000;

Future<void> main(List<String> names) async {
  final frames = Directory.systemTemp.createTempSync('doc_images');
  try {
    await _run(
      'flutter',
      [
        'test',
        'doc_images/render.dart',
        if (names.isNotEmpty) ...['--name', '^(${names.join('|')})\$'],
      ],
      workingDirectory: 'example/sa_flutter_app',
      environment: {'DOC_IMAGES_OUTPUT': frames.path},
    );
    Directory(_output).createSync(recursive: true);
    await Future.wait(frames.listSync().whereType<Directory>().map(_encode));
  } finally {
    frames.deleteSync(recursive: true);
  }
}

/// Turns the frames in [directory] into an image.
Future<void> _encode(Directory directory) async {
  final name = directory.uri.pathSegments.lastWhere((it) => it.isNotEmpty);
  final isAnimated = directory.listSync().length > 1;
  final image = File('$_output/$name.${isAnimated ? 'gif' : 'png'}');

  await _run('ffmpeg', [
    ...['-v', 'error', '-y', '-framerate', '25'],
    ...['-i', '${directory.path}/%04d.png'],
    if (isAnimated) ...[
      '-vf',
      'split[a][b];[a]palettegen=max_colors=96:stats_mode=full[palette];'
          '[b][palette]paletteuse=dither=none:diff_mode=rectangle',
    ],
    image.path,
  ]);

  final bytes = image.lengthSync();
  stdout.writeln('${image.path}: ${bytes ~/ 1000} KB');
  if (bytes > _maxBytes) {
    throw FileSystemException(
      'Larger than ${_maxBytes ~/ 1000} KB',
      image.path,
    );
  }
}

Future<void> _run(
  String command,
  List<String> arguments, {
  String? workingDirectory,
  Map<String, String>? environment,
}) async {
  final result = await Process.run(
    command,
    arguments,
    workingDirectory: workingDirectory,
    environment: environment,
  );
  if (result.exitCode != 0) {
    throw ProcessException(
      command,
      arguments,
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
}
