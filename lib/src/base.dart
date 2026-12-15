import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'oklch.dart';
import 'tokens.g.dart';

/// Tom dos cinzas do tema: fundo, card, borda e texto.
enum AmilBase {
  /// Azulado. É o padrão.
  slate(255),
  neutral(null),
  stone(60),
  olive(115),
  mauve(320);

  const AmilBase(this._hue);

  /// Matiz em graus. Nulo é cinza puro.
  final double? _hue;
}

/// Cinzas do tema no tom de [base]. A luz não muda, para manter o contraste.
Map<MixToken<Object>, Object> baseTokens(AmilBase base, Brightness brightness) {
  if (base == .slate) return const {};
  final source = brightness == .light ? lightTokens : darkTokens;
  final hue = base._hue;
  return {
    for (final token in [
      $background,
      $foreground,
      $card,
      $popover,
      $sidebar,
      $muted,
      $mutedForeground,
      $accent,
      $secondary,
      $border,
      $input,
    ])
      token: () {
        final color = Oklch.fromColor(source[token]! as Color);
        return Oklch(
          color.l,
          hue == null ? 0 : color.c,
          (hue ?? 0) * pi / 180,
        ).toColor();
      }(),
  };
}
