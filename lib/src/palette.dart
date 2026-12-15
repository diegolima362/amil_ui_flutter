import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'oklch.dart';
import 'tokens.g.dart';

/// Como seleção, link, foco e gráfico saem da cor principal.
enum AmilPalette {
  /// O matiz da cor principal, na força padrão.
  tonal,

  /// O mesmo matiz, com pouca cor.
  muted,

  /// O mesmo matiz, com mais cor.
  vibrant,

  /// Cinzas. Só a cor principal aparece.
  monochrome,

  /// Matizes vizinhos.
  analogous,

  /// Seleção e metade dos gráficos no matiz oposto.
  complementary;

  double get _chroma => switch (this) {
    .monochrome => 0,
    .muted => 0.45,
    .vibrant => 1.5,
    _ => 1,
  };

  /// Desvio do matiz, em graus, na seleção.
  double get _softShift => switch (this) {
    .analogous => 35,
    .complementary => 180,
    _ => 0,
  };

  /// Força da cor no botão secundário, que fora do padrão deixa de ser cinza.
  double get _secondaryChroma => switch (this) {
    .monochrome => 0,
    .muted => 0.02,
    .vibrant => 0.08,
    .complementary => 0.06,
    _ => 0.035,
  };

  List<double> get _chartShifts => switch (this) {
    .vibrant => const [0, 25, 0, -25, 0],
    .analogous => const [60, 30, 0, -30, -60],
    .complementary => const [180, 0, 180, 0, 180],
    _ => const [0, 0, 0, 0, 0],
  };
}

/// Tons derivados de [primary] no modo [palette], sobre as superfícies de
/// [base]. A cor principal e as cores de status não mudam.
Map<MixToken<Object>, Object> paletteTokens(
  Color primary,
  AmilPalette palette,
  Brightness brightness,
  Map<MixToken<Object>, Object> base,
) {
  final defaults = brightness == .light ? lightTokens : darkTokens;
  final color = Oklch.fromColor(primary);
  final reference = Oklch.fromColor(defaults[$primary]! as Color);
  final scale = min(1.0, color.c / reference.c) * palette._chroma;

  Oklch tint(ColorToken token, [double shift = 0]) {
    final source = Oklch.fromColor(defaults[token]! as Color);
    return Oklch(source.l, source.c * scale, color.h + shift * pi / 180);
  }

  final surfaces = [
    for (final token in [$background, $card, $popover, $muted])
      base[token]! as Color,
  ];
  final shift = palette._softShift;
  final soft = tint($primarySoft, shift).toColor();
  final secondarySource = Oklch.fromColor(defaults[$secondary]! as Color);
  final secondary = Oklch(
    secondarySource.l,
    palette._secondaryChroma * min(1, color.c / reference.c),
    color.h + shift * pi / 180,
  ).toColor();
  const charts = [$chart1, $chart2, $chart3, $chart4, $chart5];
  return {
    $primarySoft: soft,
    $primarySoftForeground: readable(
      tint($primarySoftForeground, shift),
      [soft],
      4.5,
      brightness,
    ),
    $secondary: secondary,
    $secondaryForeground: readable(
      Oklch.fromColor(base[$foreground]! as Color),
      [secondary],
      4.5,
      brightness,
    ),
    $link: readable(tint($link), surfaces, 4.5, brightness),
    $ring: readable(tint($ring), surfaces, 3, brightness),
    for (final (index, token) in charts.indexed)
      token: tint(token, palette._chartShifts[index]).toColor(),
  };
}

/// A cor exata do app no botão secundário, com texto preto ou branco.
Map<MixToken<Object>, Object> secondaryTokens(Color secondary) {
  const white = Color(0xFFFFFFFF);
  return {
    $secondary: secondary.withValues(alpha: 1),
    $secondaryForeground: contrastRatio(white, secondary) >= 4.5
        ? white
        : const Color(0xFF000000),
  };
}
