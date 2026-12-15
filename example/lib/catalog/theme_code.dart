import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'settings.dart';

/// `4` em vez de `4.0`.
String formatNumber(double value) {
  final rounded = (value * 1000).round() / 1000;
  return rounded % 1 == 0 ? '${rounded.toInt()}' : '$rounded';
}

String hexOf(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

/// Nome do token no código Dart: `primary-soft` vira `$primarySoft`.
String dartName(String token) {
  final [first, ...rest] = token.split('-');
  return '\$$first${rest.map((part) => part[0].toUpperCase() + part.substring(1)).join()}';
}

String _color(Color color) =>
    'Color(0x${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';

const usageCode = '''
MaterialApp(
  builder: (context, child) => AmilScope(
    theme: appTheme,
    child: child!,
  ),
)''';

/// O arquivo Dart com todos os tokens do design system em edição.
String themeFile(CatalogSettings settings) {
  final theme = settings.theme;
  // Sem as fontes, que o arquivo aplica pelo nome.
  final text = AmilTheme(
    titleType: theme.titleType,
    labelType: theme.labelType,
  ).shared;
  return [
    "import 'package:amil_ui/amil_ui.dart';",
    "import 'package:flutter/widgets.dart';",
    if (settings.font != null ||
        settings.titleFont != null ||
        settings.subtitleFont != null)
      "import 'package:google_fonts/google_fonts.dart';",
    '',
    '/// Every token of the app. Edit the values here: Mix styles and native',
    '/// widgets both read them.',
    'final appTheme = AmilTheme(',
    for (final (name, font) in [
      ('font', settings.font),
      ('titleFont', settings.titleFont),
      ('subtitleFont', settings.subtitleFont),
    ])
      if (font != null) '  $name: GoogleFonts.${font.name},',
    '  radius: ${formatNumber(theme.radius)},',
    '  spacing: ${formatNumber(theme.spacing)},',
    if (theme.density != AmilDensity.standard)
      '  density: AmilDensity.${theme.density.name},',
    if (theme.controlRadius case final radius?)
      '  controlRadius: ${formatNumber(radius)},',
    if (theme.corner != AmilCorner.rounded)
      '  corner: AmilCorner.${theme.corner.name},',
    if (theme.borderWidth != 1)
      '  borderWidth: ${formatNumber(theme.borderWidth)},',
    if (theme.buttonFill != AmilFill.solid)
      '  buttonFill: AmilFill.${theme.buttonFill.name},',
    if (theme.iconWeight case final weight?)
      '  iconWeight: ${formatNumber(weight)},',
    if (theme.background case final background?) ...[
      '  background: const AmilBackground(',
      '    AmilPattern.${background.pattern.name},',
      '    light: [${background.light.map(_color).join(', ')}],',
      '    dark: [${background.dark.map(_color).join(', ')}],',
      '    size: ${formatNumber(background.size)},',
      '    stroke: ${formatNumber(background.stroke)},',
      '  ),',
    ],
    if (theme.surface != AmilSurface.adaptive)
      '  surface: AmilSurface.${theme.surface.name},',
    if (theme.contrast case final contrast?)
      '  contrast: AmilContrast.${contrast.name},',
    '  text: {',
    for (final MapEntry(key: token, value: style) in text.entries)
      if (token is TextStyleToken && style is TextStyle)
        ..._textStyle(token.name, style),
    '  },',
    '  sizes: {',
    for (final MapEntry(key: token, value: size) in {
      ...sharedTokens,
      ...theme.density.sizes,
    }.entries)
      if (token is DoubleToken)
        '    ${dartName(token.name)}: ${formatNumber(size as double)},',
    '  },',
    for (final brightness in Brightness.values.reversed) ...[
      '  ${brightness.name}: {',
      ..._colors(theme.colors(brightness)),
      '  },',
    ],
    ');',
    '',
  ].join('\n');
}

List<String> _textStyle(String name, TextStyle style) {
  final size = style.fontSize!;
  return [
    '    ${dartName(name)}: const TextStyle(',
    '      fontSize: ${formatNumber(size)},',
    '      height: ${(size * style.height!).round()} / ${formatNumber(size)},',
    '      fontWeight: FontWeight.w${style.fontWeight!.value},',
    "      fontVariations: [FontVariation('wght', ${style.fontWeight!.value})],",
    '      letterSpacing: ${formatNumber(style.letterSpacing!)},',
    '    ),',
  ];
}

List<String> _colors(Map<MixToken<Object>, Object> tokens) => [
  for (final token in colorTokens)
    '    ${dartName(token.name)}: const ${_color(tokens[token]! as Color)},',
  for (final token in [$shadowSm, $shadowMd, $shadowLg])
    ..._shadows(token.name, tokens[token]! as List<BoxShadow>),
];

List<String> _shadows(String name, List<BoxShadow> shadows) => [
  if (shadows.isEmpty)
    '    ${dartName(name)}: const <BoxShadow>[],'
  else ...[
    '    ${dartName(name)}: const [',
    for (final shadow in shadows) ...[
      '      BoxShadow(',
      '        color: ${_color(shadow.color)},',
      '        offset: Offset(${formatNumber(shadow.offset.dx)}, ${formatNumber(shadow.offset.dy)}),',
      '        blurRadius: ${formatNumber(shadow.blurRadius)},',
      '      ),',
    ],
    '    ],',
  ],
];
