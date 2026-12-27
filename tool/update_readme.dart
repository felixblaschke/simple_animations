/// Updates the generated parts of the Markdown files:
///
/// - `<!-- #code path/to/file.dart -->` embeds a Dart file. The path is relative
///   to the Markdown file. Use `// #begin` and `// #end` in the Dart file to
///   embed only the lines in between.
/// - `<!-- #toc -->` lists all `##` and `###` headlines.
///
/// Both need a closing `<!-- // end of #code -->` or `<!-- // end of #toc -->`.
/// Everything in between is replaced.
///
/// Run from the project root: `dart run tool/update_readme.dart`
library;

import 'dart:io';

const _markdownFiles = [
  'README.md',
  'doc/first_animation.md',
  'doc/natural_movement.md',
  'doc/playback.md',
  'doc/many_values.md',
  'doc/independent_animations.md',
  'doc/polish.md',
  'doc/reference.md',
  'example/example.md',
];

void main() {
  for (final path in _markdownFiles) {
    final file = File(path);
    var content = file.readAsStringSync();

    content = _replaceBlocks(
      content,
      command: 'code',
      generate: (codePath) => _codeBlock(File('${file.parent.path}/$codePath')),
    );
    content = _replaceBlocks(
      content,
      command: 'toc',
      generate: (_) => _tableOfContents(content),
    );

    file.writeAsStringSync(content);
    stdout.writeln('Updated $path');
  }
}

/// Replaces everything between the start and end comments of [command].
String _replaceBlocks(
  String content, {
  required String command,
  required String Function(String argument) generate,
}) {
  final start = '<!-- #$command';
  final end = '<!-- // end of #$command -->';

  if (start.allMatches(content).length != end.allMatches(content).length) {
    throw FormatException('Every "$start" needs a matching "$end"');
  }

  return content.replaceAllMapped(
    RegExp('($start ?(.*?) ?-->\n).*?$end', dotAll: true),
    (match) => '${match[1]}${generate(match[2]!)}\n$end',
  );
}

String _codeBlock(File file) {
  var lines = file.readAsLinesSync();

  final begin = lines.indexWhere((line) => line.trim() == '// #begin');
  final end = lines.indexWhere((line) => line.trim() == '// #end');
  if ((begin == -1) != (end == -1) || end < begin) {
    throw FormatException('"// #begin" and "// #end" do not match', file.path);
  }

  if (begin != -1) {
    final indent = lines[begin].indexOf('//');
    lines = [
      for (final line in lines.sublist(begin + 1, end))
        line.trim().isEmpty ? '' : line.substring(indent),
    ];
  }

  return '```dart\n${lines.join('\n').trimRight()}\n```';
}

String _tableOfContents(String content) {
  const title = '## Table of Contents';
  final result = StringBuffer(title);
  final links = <String>{};

  // Lines starting with "#" inside of code blocks are no headlines.
  final text = content.replaceAll(
    RegExp('^```.*?^```', multiLine: true, dotAll: true),
    '',
  );

  for (final match in RegExp(
    r'^(###?) (.+)$',
    multiLine: true,
  ).allMatches(text)) {
    if (match[0] == title) continue;

    final headline = match[2]!;
    final link = headline
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\- ]'), '')
        .replaceAll(' ', '-');

    // GitHub and pub.dev create different links for duplicate headlines.
    if (!links.add(link)) {
      throw FormatException('Headline is not unique: "$headline"');
    }

    result.write(
      match[1] == '##'
          ? '\n\n[**$headline**](#$link)'
          : '\n  - [$headline](#$link)',
    );
  }

  return result.toString();
}
