// Gera lib/src/tokens.g.dart a partir de tool/tokens.json.
// Na raiz do pacote, rode: dart run tool/generate_tokens.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

typedef Json = Map<String, dynamic>;

void main() => File('lib/src/tokens.g.dart').writeAsStringSync(
  generate(jsonDecode(File('tool/tokens.json').readAsStringSync()) as Json),
);

final _oklch = RegExp(r'^oklch\(([\d.]+) ([\d.]+) ([\d.]+)(?: / ([\d.]+))?\)$');

List<double> _toLinear(double l, double c, double h) {
  final (a, b) = (c * cos(h), c * sin(h));
  final x = pow(l + 0.3963377774 * a + 0.2158037573 * b, 3);
  final y = pow(l - 0.1055613458 * a - 0.0638541728 * b, 3);
  final z = pow(l - 0.0894841775 * a - 1.291485548 * b, 3);
  return [
    4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z,
    -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z,
    -0.0041960863 * x - 0.7034186147 * y + 1.707614701 * z,
  ];
}

/// Converte `oklch(...)` em AARRGGBB. Fora do sRGB, reduz só o croma.
String toArgbHex(String value) {
  final match = _oklch.firstMatch(value);
  if (match == null) throw FormatException('Cor inválida', value);
  final l = double.parse(match[1]!);
  final h = double.parse(match[3]!) * pi / 180;
  var chroma = double.parse(match[2]!);
  bool fits(double c) =>
      _toLinear(l, c, h).every((v) => v >= -0.0001 && v <= 1.0001);
  if (!fits(chroma)) {
    var (low, high) = (0.0, chroma);
    for (var i = 0; i < 24; i++) {
      final middle = (low + high) / 2;
      if (fits(middle)) {
        low = middle;
      } else {
        high = middle;
      }
    }
    chroma = low;
  }
  return [
    (double.parse(match[4] ?? '1') * 255).round(),
    for (final v in _toLinear(l, chroma, h).map((v) => v.clamp(0.0, 1.0)))
      (255 * (v <= 0.0031308 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055))
          .round(),
  ].map((v) => v.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
}

String _camel(String name) =>
    name.replaceAllMapped(RegExp(r'-(\w)'), (m) => m[1]!.toUpperCase());

String _prefixed(String prefix, String name) =>
    '$prefix${name[0].toUpperCase()}${_camel(name.substring(1))}';

String _double(num value) {
  final rounded = double.parse(value.toStringAsFixed(3));
  return rounded == 0 ? '0.0' : '$rounded';
}

String _declare(String type, Iterable<(String, String)> names) =>
    [for (final (id, key) in names) "const \$$id = $type('$key');"].join('\n');

String generate(Json t) {
  final Json colors = t['color'];
  final Json texts = t['text'];
  final Json spaces = t['space'];
  final Json radii = t['radius'];
  final Json sizes = t['size'];
  final Json shadows = t['shadow'];
  final Json durations = t['duration'];

  Iterable<(String, String)> plain(Json group) =>
      group.keys.map((name) => (_camel(name), name));
  Iterable<(String, String)> prefixed(String prefix, Json group) =>
      group.keys.map((name) => (_prefixed(prefix, name), '$prefix-$name'));
  String lines(
    String group,
    String Function(String name, dynamic value) line,
  ) => (t[group] as Json).entries.map((e) => line(e.key, e.value)).join('\n');

  String palette(String mode) =>
      '''
final Map<MixToken<Object>, Object> ${mode}Tokens = {
${lines('color', (name, value) => '  \$${_camel(name)}: const Color(0x${toArgbHex(value[mode])}),')}
${lines('shadow', (name, value) => '''
  \$${_prefixed('shadow', name)}: const [
${[for (final s in value[mode]) '    BoxShadow(color: Color(0x${toArgbHex(s['color'])}), offset: Offset(0, ${s['y']}), blurRadius: ${s['blur']}),'].join('\n')}
  ],''')}
};''';

  return '''
// Gerado de tool/tokens.json. Não edite: rode dart run tool/generate_tokens.dart.
// dart format off

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

const fontFamily = '${t['font']['family']}';

${_declare('ColorToken', plain(colors))}

${_declare('TextStyleToken', plain(texts))}

/// `body` com mouse e `body-lg` em telas de toque.
const \$bodyDefault = TextStyleToken('body-default');

${_declare('SpaceToken', prefixed('space', spaces))}

/// Margem lateral da página. Muda com a largura da tela.
const \$gutter = SpaceToken('gutter');

${_declare('RadiusToken', prefixed('radius', radii))}
const \$radiusFull = RadiusToken('radius-full');

${_declare('DoubleToken', plain(sizes))}

/// Altura padrão de controle: `control-md` com mouse e `control-lg` no toque.
const \$control = DoubleToken('control');

${_declare('BoxShadowToken', prefixed('shadow', shadows))}

${_declare('DurationToken', durations.keys.map((name) => (_camel('duration-$name'), 'duration-$name')))}

abstract final class Breakpoints {
${lines('breakpoint', (name, px) => '  static const double ${name == '2xl' ? 'xxl' : name} = $px;')}
}

abstract final class Gutters {
${lines('gutter', (name, px) => '  static const double $name = $px;')}
}

abstract final class Durations {
${lines('duration', (name, ms) => '  static const $name = Duration(milliseconds: $ms);')}
}

abstract final class Easings {
${lines('ease', (name, curve) => '  static const ${_camel(name)} = Cubic(${curve.join(', ')});')}
}

/// Todas as cores, na ordem de `tool/tokens.json`.
const colorTokens = [
${lines('color', (name, _) => '  \$${_camel(name)},')}
];

final Map<MixToken<Object>, Object> sharedTokens = {
${lines('text', (name, s) => '''
  \$${_camel(name)}: const TextStyle(
    fontFamily: 'packages/amil_ui/\$fontFamily',
    fontSize: ${s['size']},
    height: ${s['line']} / ${s['size']},
    fontWeight: FontWeight.w${s['weight']},
    fontVariations: [FontVariation('wght', ${s['weight']})],
    letterSpacing: ${_double((s['tracking'] as num) * (s['size'] as num))},
  ),''')}
${lines('space', (name, px) => '  \$${_prefixed('space', name)}: ${_double(px)},')}
${lines('radius', (name, px) => '  \$${_prefixed('radius', name)}: const Radius.circular($px),')}
  \$radiusFull: const Radius.circular(999),
${lines('size', (name, px) => '  \$${_camel(name)}: ${_double(px)},')}
};

${['light', 'dark'].map(palette).join('\n\n')}
''';
}
