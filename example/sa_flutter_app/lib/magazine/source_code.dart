import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../brand.dart';

/// Shows a Dart file of this app. The file has to be listed as an asset in the
/// `pubspec.yaml`, so the reader always sees the code that is really running.
class SourceCode extends StatefulWidget {
  const SourceCode({required this.asset, super.key});

  final String asset;

  @override
  State<SourceCode> createState() => _SourceCodeState();
}

class _SourceCodeState extends State<SourceCode> {
  late final _code = rootBundle.loadString(widget.asset);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _code,
      builder: (context, snapshot) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText.rich(
            _highlight(snapshot.data ?? ''),
            style: const TextStyle(
              fontFamily: 'Menlo',
              fontFamilyFallback: ['Consolas', 'Roboto Mono', 'monospace'],
              fontSize: 14,
              height: 1.5,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

final _syntax = RegExp(
  r'(?<comment>//.*)'
  r"|(?<string>'[^'\n]*')"
  r'|(?<keyword>\b(?:class|const|extends|final|import|required|return|super|this)\b|@override)'
  r'|(?<number>\b\d+(?:\.\d+)?\b)'
  r'|(?<type>\b(?:[A-Z]\w*|double|int|bool)\b)',
);

const _syntaxColors = {
  'comment': Color(0xFF8A88A8),
  'string': brandGreen,
  'keyword': brandPurple,
  'number': brandOrange,
  'type': brandYellow,
};

TextSpan _highlight(String code) {
  final spans = <TextSpan>[];
  var end = 0;

  for (final match in _syntax.allMatches(code)) {
    final kind = _syntaxColors.keys.firstWhere(
      (name) => match.namedGroup(name) != null,
    );
    spans
      ..add(TextSpan(text: code.substring(end, match.start)))
      ..add(
        TextSpan(
          text: match[0],
          style: TextStyle(color: _syntaxColors[kind]),
        ),
      );
    end = match.end;
  }

  return TextSpan(
    children: [
      ...spans,
      TextSpan(text: code.substring(end)),
    ],
  );
}
