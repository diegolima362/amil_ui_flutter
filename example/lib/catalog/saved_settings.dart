import 'dart:async';
import 'dart:convert';

import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fonts.dart';
import 'settings.dart';

const _key = 'design-system';

/// Restaura o design system guardado neste aparelho e guarda cada mudança.
Future<CatalogSettings> loadSettings() async {
  final settings = CatalogSettings();
  final SharedPreferences preferences;
  try {
    preferences = await SharedPreferences.getInstance();
    decodeSettings(settings, preferences.getString(_key));
  } catch (error) {
    // Navegador com armazenamento bloqueado. O criador funciona sem guardar.
    debugPrint('Design system not restored: $error');
    return settings;
  }
  Timer? pending;
  settings.addListener(() {
    // Arrastar no seletor de cor avisa a cada quadro.
    pending?.cancel();
    pending = Timer(const Duration(milliseconds: 250), () async {
      try {
        await preferences.setString(_key, encodeSettings(settings));
      } catch (error) {
        debugPrint('Design system not saved: $error');
      }
    });
  });
  return settings;
}

String encodeSettings(CatalogSettings settings) {
  Map<String, int> colors(Map<ColorToken, Color> tokens) => {
    for (final MapEntry(key: token, value: color) in tokens.entries)
      token.name: color.toARGB32(),
  };
  return jsonEncode({
    'brightness': settings.brightness?.name,
    'touch': settings.touch,
    'brand': settings.brand?.toARGB32(),
    'secondary': settings.secondary?.toARGB32(),
    'vibe': settings.vibe.name,
    'density': settings.density.name,
    'palette': settings.palette.name,
    'base': settings.base.name,
    'contrast': settings.contrast?.name,
    'radius': settings.radius,
    'spacing': settings.spacing,
    'elevation': settings.elevation,
    'surface': settings.surface.name,
    'controlRadius': settings.controlRadius,
    'corner': settings.corner.name,
    'borderWidth': settings.borderWidth,
    'shadow': {
      'style': settings.shadow.style.name,
      'dx': settings.shadow.offset.dx,
      'dy': settings.shadow.offset.dy,
      'light': settings.shadow.light?.toARGB32(),
      'dark': settings.shadow.dark?.toARGB32(),
    },
    'buttonFill': settings.buttonFill.name,
    'background': switch (settings.background) {
      null => null,
      final background => {
        'pattern': background.pattern.name,
        'light': [for (final color in background.light) color.toARGB32()],
        'dark': [for (final color in background.dark) color.toARGB32()],
        'size': background.size,
        'stroke': background.stroke,
      },
    },
    'iconWeight': settings.iconWeight,
    'titleType': _encodeType(settings.titleType),
    'labelType': _encodeType(settings.labelType),
    'font': settings.font?.name,
    'titleFont': settings.titleFont?.name,
    'subtitleFont': settings.subtitleFont?.name,
    'presetLight': colors(settings.presetLight),
    'presetDark': colors(settings.presetDark),
    'light': colors(settings.light),
    'dark': colors(settings.dark),
    'recent': [for (final color in settings.recent) color.toARGB32()],
  });
}

Map<String, num?> _encodeType(AmilType type) => {
  'weight': type.weight,
  'letterSpacing': type.letterSpacing,
  'scale': type.scale,
};

AmilType _decodeType(Object? data) {
  if (data is! Map<String, Object?>) return const AmilType();
  double? number(String key, double min, double max) => switch (data[key]) {
    final num value => value.toDouble().clamp(min, max),
    _ => null,
  };
  return AmilType(
    weight: switch (number('weight', 100, 900)) {
      null => null,
      final weight => (weight / 100).round() * 100,
    },
    letterSpacing: number('letterSpacing', -0.1, 0.2),
    scale: number('scale', 0.8, 1.6) ?? 1,
  );
}

AmilShadow _decodeShadow(Object? data) {
  if (data is! Map<String, Object?>) return const AmilShadow.soft();
  Color? color(String key) =>
      data[key] is int ? Color(data[key]! as int) : null;
  double number(String key) => switch (data[key]) {
    final num value => value.toDouble().clamp(-12, 12),
    _ => 4,
  };
  return switch (data['style']) {
    'hard' => AmilShadow.hard(
      offset: Offset(number('dx'), number('dy')),
      light: color('light'),
      dark: color('dark'),
    ),
    'glow' => AmilShadow.glow(light: color('light'), dark: color('dark')),
    _ => const AmilShadow.soft(),
  };
}

AmilBackground? _decodeBackground(Object? data) {
  if (data is! Map<String, Object?>) return null;
  final pattern = AmilPattern.values
      .where((pattern) => pattern.name == data['pattern'])
      .firstOrNull;
  List<Color> colors(String key) => [
    if (data[key] case final List<Object?> saved)
      for (final value in saved.whereType<int>()) Color(value),
  ];
  double number(String key, double fallback) => switch (data[key]) {
    final num value => value.toDouble().clamp(1, 64),
    _ => fallback,
  };
  return pattern == null
      ? null
      : AmilBackground(
          pattern,
          light: colors('light'),
          dark: colors('dark'),
          size: number('size', 24),
          stroke: number('stroke', 1),
        );
}

/// Campo ausente ou inválido fica no padrão, porque [source] pode ser de outra
/// versão do criador.
void decodeSettings(CatalogSettings settings, String? source) {
  if (source == null) return;
  final Object? json;
  try {
    json = jsonDecode(source);
  } on FormatException {
    return;
  }
  if (json is! Map<String, Object?>) return;
  final data = json;

  T? named<T extends Enum>(String key, List<T> values) =>
      values.where((value) => value.name == data[key]).firstOrNull;
  Color? color(Object? value) => value is int ? Color(value) : null;
  // Fora do limite, o controle deslizante falharia.
  double number(String key, double fallback, double min, double max) =>
      switch (data[key]) {
        final num value => value.toDouble().clamp(min, max),
        _ => fallback,
      };
  Map<ColorToken, Color> colors(String key) => {
    if (data[key] case final Map<String, Object?> saved)
      for (final token in colorTokens) token: ?color(saved[token.name]),
  };

  settings.update(() {
    settings
      ..brightness = named('brightness', Brightness.values)
      ..touch = data['touch'] is bool ? data['touch']! as bool : null
      ..brand = color(data['brand'])
      ..secondary = color(data['secondary'])
      ..vibe = named('vibe', AmilVibe.values) ?? settings.vibe
      ..density = named('density', AmilDensity.values) ?? settings.density
      ..palette = named('palette', AmilPalette.values) ?? settings.palette
      ..base = named('base', AmilBase.values) ?? settings.base
      ..contrast = named('contrast', AmilContrast.values)
      ..radius = number('radius', settings.radius, 0, 16)
      ..spacing = number('spacing', settings.spacing, 3, 6)
      ..elevation = number('elevation', settings.elevation, 0, 4)
      ..surface = named('surface', AmilSurface.values) ?? settings.surface
      ..controlRadius = data['controlRadius'] is num
          ? number('controlRadius', 8, 0, 999)
          : null
      ..corner = named('corner', AmilCorner.values) ?? settings.corner
      ..borderWidth = number('borderWidth', settings.borderWidth, 0, 3)
      ..shadow = _decodeShadow(data['shadow'])
      ..buttonFill = named('buttonFill', AmilFill.values) ?? settings.buttonFill
      ..background = _decodeBackground(data['background'])
      ..iconWeight = data['iconWeight'] is num
          ? number('iconWeight', 400, 100, 700)
          : null
      ..titleType = _decodeType(data['titleType'])
      ..labelType = _decodeType(data['labelType'])
      ..font = named('font', CatalogFont.values)
      ..titleFont = named('titleFont', CatalogFont.values)
      ..subtitleFont = named('subtitleFont', CatalogFont.values)
      ..presetLight.addAll(colors('presetLight'))
      ..presetDark.addAll(colors('presetDark'))
      ..light.addAll(colors('light'))
      ..dark.addAll(colors('dark'));
    if (data['recent'] case final List<Object?> recent) {
      settings.recent.addAll(recent.map(color).nonNulls.take(8));
    }
  });
}
