import 'dart:async';

import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Código de um arquivo de `lib/examples`.
class ExampleCode extends StatefulWidget {
  const ExampleCode({required this.file, super.key});

  final String file;

  @override
  State<ExampleCode> createState() => _ExampleCodeState();
}

class _ExampleCodeState extends State<ExampleCode> {
  late final Future<String> _code = rootBundle
      .loadString('lib/examples/${widget.file}')
      .then((code) => code.trimRight());

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _code,
    builder: (context, snapshot) {
      if (snapshot.hasError) return Text('Could not read ${widget.file}.');
      final code = snapshot.data;
      return code == null ? const SizedBox(height: 120) : CodeBlock(code);
    },
  );
}

class CodeBlock extends StatefulWidget {
  const CodeBlock(this.code, {super.key});

  final String code;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock> {
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    _reset?.cancel();
    setState(
      () => _reset = Timer(
        const Duration(seconds: 2),
        () => setState(() => _reset = null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copied = _reset != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: $space3.resolve(context),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            icon: Icon(
              copied ? Symbols.check_rounded : Symbols.content_copy_rounded,
            ),
            label: Text(copied ? 'Copied' : 'Copy'),
            onPressed: () => _copy(),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Text.rich(
            TextSpan(children: _highlight(context, widget.code)),
            softWrap: false,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              height: 20 / 13,
              color: $foreground.resolve(context),
            ),
          ),
        ),
      ],
    );
  }
}

final _tokens = RegExp(
  r"(?<comment>//[^\n]*)"
  r"|(?<string>'(?:\\.|[^'\\\n])*')"
  r'|(?<keyword>\b(?:import|class|extends|final|const|return|super|required|'
  r'override|void|if|else|for|in|switch|case|static|late|true|false|null|'
  r'this|async|await|new|with|enum)\b)'
  r'|(?<type>\b[A-Z]\w*)',
);

List<TextSpan> _highlight(BuildContext context, String code) {
  final spans = <TextSpan>[];
  var end = 0;
  for (final match in _tokens.allMatches(code)) {
    final color = switch (match) {
      _ when match.namedGroup('comment') != null => $mutedForeground,
      _ when match.namedGroup('string') != null => $success,
      _ when match.namedGroup('keyword') != null => $destructive,
      _ => $info,
    };
    spans
      ..add(TextSpan(text: code.substring(end, match.start)))
      ..add(
        TextSpan(
          text: match[0],
          style: TextStyle(color: color.resolve(context)),
        ),
      );
    end = match.end;
  }
  return spans..add(TextSpan(text: code.substring(end)));
}
