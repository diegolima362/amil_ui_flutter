import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'oklch.dart';
import 'tokens.g.dart';

/// Tokens de marca calculados a partir de [brand], sobre as superfícies de [base].
///
/// `primary` é a cor recebida. Os outros tons usam o matiz dela com a luz do
/// tema padrão, ajustada até cumprir 4,5:1 em texto e 3:1 em foco e contorno.
Map<MixToken<Object>, Object> brandTokens(
  Color brand,
  Brightness brightness, {
  Map<MixToken<Object>, Object>? base,
}) {
  base ??= brightness == .light ? lightTokens : darkTokens;
  Color token(ColorToken token) => base![token]! as Color;

  const white = Color(0xFFFFFFFF);
  const black = Color(0xFF000000);
  final primary = brand.withValues(alpha: 1);
  final color = Oklch.fromColor(primary);
  final lightText = contrastRatio(white, primary) >= 4.5;
  final chromaScale = min(1.0, color.c / Oklch.fromColor(token($primary)).c);

  Oklch tint(ColorToken source) {
    final reference = Oklch.fromColor(token(source));
    return Oklch(reference.l, reference.c * chromaScale, color.h);
  }

  final surfaces = [
    for (final surface in [$background, $card, $popover, $muted])
      token(surface),
  ];
  final soft = tint($primarySoft).toColor();

  return {
    $primary: primary,
    $primaryBorder: readable(color, surfaces.sublist(0, 3), 3, brightness),
    $primaryHover: Oklch(
      (color.l + (lightText ? -0.05 : 0.05)).clamp(0, 1),
      color.c,
      color.h,
    ).toColor(),
    $primaryForeground: lightText ? white : black,
    $primarySoft: soft,
    $primarySoftForeground: readable(
      tint($primarySoftForeground),
      [soft],
      4.5,
      brightness,
    ),
    $link: readable(tint($link), surfaces, 4.5, brightness),
    $ring: readable(tint($ring), surfaces, 3, brightness),
  };
}
