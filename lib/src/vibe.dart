import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'contrast_pairs.dart';
import 'oklch.dart';
import 'tokens.g.dart';

/// Como a cor principal se espalha pelo app. Ela mesma nunca muda.
enum AmilVibe {
  /// Superfícies cinza e cor nas ações. É o padrão.
  balanced,

  /// Só a ação principal tem cor. Seleção e gráficos ficam quase cinza.
  quiet,

  /// Fundos e cards puxam de leve para a cor principal.
  tinted,

  /// Fundos claros e coloridos, com seleção e gráficos em matizes vizinhos.
  pastel,

  /// Fundos limpos, seleção forte e gráficos de várias cores. No escuro, o fundo
  /// é quase preto.
  vivid,

  /// O fundo do app é um tom forte da cor principal, e os cards ficam limpos.
  drenched,

  /// Areia, argila e oliva, com pouca cor.
  earthy;

  /// Se os fundos seguem o vibe em vez de `AmilTheme.base`.
  bool get tintsSurfaces =>
      !const [AmilVibe.balanced, quiet, vivid].contains(this);

  /// Luz e cor do fundo e do card, e a cor do resto dos tons neutros.
  (_Tone background, _Tone card, double neutral)? _surfaces(bool dark) =>
      switch (this) {
        .balanced || .quiet => null,
        .tinted =>
          dark
              ? ((0.19, 0.025), (0.23, 0.028), 0.03)
              : ((0.95, 0.024), (0.985, 0.009), 0.022),
        .pastel =>
          dark
              ? ((0.24, 0.045), (0.285, 0.045), 0.045)
              : ((0.925, 0.048), (0.985, 0.012), 0.034),
        .vivid => dark ? ((0.12, 0), (0.17, 0), 0) : null,
        .drenched =>
          dark
              ? ((0.31, 0.1), (0.2, 0.035), 0.035)
              : ((0.82, 0.12), (0.985, 0.008), 0.018),
        .earthy =>
          dark
              ? ((0.2, 0.016), (0.24, 0.02), 0.02)
              : ((0.94, 0.026), (0.98, 0.013), 0.024),
      };
}

/// Luz e croma.
typedef _Tone = (double, double);

const _earth = 75 * pi / 180;
const _charts = [$chart1, $chart2, $chart3, $chart4, $chart5];

/// Cores apagadas, como preto e cinza, não tingem o app.
double _strength(Oklch color) => min(1, color.c / 0.12);

/// Os tons neutros de [vibe] para a cor [primary]. Vazio quando ficam os de
/// `AmilTheme.base`.
Map<MixToken<Object>, Object> vibeSurfaceTokens(
  AmilVibe vibe,
  Color primary,
  Brightness brightness,
) {
  final dark = brightness == .dark;
  final surfaces = vibe._surfaces(dark);
  if (surfaces == null) return const {};
  final color = Oklch.fromColor(primary);
  final earthy = vibe == .earthy;
  final hue = earthy ? _earth : color.h;
  final strength = earthy ? 1.0 : _strength(color);
  final (background, card, neutral) = surfaces;

  Color tone(double l, double c) => Oklch(l, c * strength, hue).toColor();
  // No claro os tons descem a partir do card. No escuro, sobem.
  Color step(double amount) =>
      tone(card.$1 + (dark ? amount : -amount), neutral);
  final foreground = tone(dark ? 0.95 : 0.22, neutral);
  return {
    $background: tone(background.$1, background.$2),
    $card: tone(card.$1, card.$2),
    $sidebar: tone(card.$1, card.$2),
    $popover: dark ? step(0.04) : tone(card.$1, card.$2),
    $muted: step(dark ? 0.05 : 0.03),
    $accent: step(dark ? 0.08 : 0.05),
    $secondary: step(dark ? 0.12 : 0.07),
    $border: step(dark ? 0.14 : 0.1),
    $input: step(dark ? 0.3 : 0.35),
    $foreground: foreground,
    $secondaryForeground: foreground,
    $mutedForeground: tone(dark ? 0.74 : 0.48, neutral),
  };
}

/// Seleção e gráficos de [vibe]. Vazio quando ficam os de `AmilTheme.palette`.
Map<MixToken<Object>, Object> vibeAccentTokens(
  AmilVibe vibe,
  Color primary,
  Brightness brightness,
) {
  final dark = brightness == .dark;
  final color = Oklch.fromColor(primary);
  final strength = _strength(color);
  Color tone(double l, double c, double degrees) =>
      Oklch(l, c * strength, color.h + degrees * pi / 180).toColor();
  Color earth(double l, double c, double degrees) =>
      Oklch(l, c, degrees * pi / 180).toColor();

  final (Color soft, List<Color> charts) = switch (vibe) {
    .balanced || .tinted || .drenched => (const Color(0x00000000), const []),
    .quiet => (
      tone(dark ? 0.32 : 0.92, 0.008, 0),
      [
        for (final l
            in dark
                ? const [0.82, 0.7, 0.58, 0.48, 0.38]
                : const [0.4, 0.52, 0.64, 0.74, 0.83])
          tone(l, 0.02, 0),
      ],
    ),
    .pastel => (
      tone(dark ? 0.38 : 0.89, 0.06, 45),
      [
        for (final shift in const [0.0, 55.0, 110.0, -55.0, 180.0])
          tone(dark ? 0.8 : 0.74, 0.1, shift),
      ],
    ),
    .vivid => (
      tone(dark ? 0.36 : 0.87, 0.12, 0),
      [
        for (final shift in const [0.0, 72.0, 144.0, 216.0, 288.0])
          tone(dark ? 0.75 : 0.63, 0.2, shift),
      ],
    ),
    .earthy => (
      earth(dark ? 0.36 : 0.88, 0.045, 80),
      [
        for (final hue in const [45.0, 85.0, 120.0, 25.0, 200.0])
          earth(dark ? 0.72 : 0.56, hue == 200 ? 0.035 : 0.085, hue),
      ],
    ),
  };
  if (charts.isEmpty) return const {};
  final softTone = Oklch.fromColor(soft);
  return {
    $primarySoft: soft,
    $primarySoftForeground: readable(
      Oklch(dark ? 0.9 : 0.36, softTone.c, softTone.h),
      [soft],
      4.5,
      brightness,
    ),
    for (final (index, token) in _charts.indexed) token: charts[index],
  };
}

/// Ajusta só a luz de textos, estados, foco e contorno, até lerem em todos os
/// fundos de [tokens].
Map<MixToken<Object>, Object> readableTokens(
  Map<MixToken<Object>, Object> tokens,
  Brightness brightness,
) => {
  for (final token in [
    $mutedForeground,
    $link,
    $success,
    $warning,
    $destructive,
    $info,
    $input,
    $ring,
    $primaryBorder,
  ])
    token: () {
      final pairs = contrastPairs.where((pair) => pair.$1 == token);
      return readable(
        Oklch.fromColor(tokens[token]! as Color),
        pairs.map((pair) => tokens[pair.$2]! as Color),
        pairs.first.$3,
        brightness,
      );
    }(),
};
