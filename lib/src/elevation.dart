import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'character.dart';
import 'tokens.g.dart';

/// As sombras do tema. [strength] 1 é o padrão, e zero tira todas.
///
/// [colors] dá a cor da sombra dura e do brilho quando [shadow] não traz uma.
Map<MixToken<Object>, Object> elevationTokens(
  double strength,
  Brightness brightness, {
  AmilShadow shadow = const .soft(),
  Map<MixToken<Object>, Object> colors = const {},
}) {
  assert(strength >= 0, 'A elevação não pode ser negativa.');
  final source = brightness == .light ? lightTokens : darkTokens;
  Color color(ColorToken fallback) =>
      (brightness == .light ? shadow.light : shadow.dark) ??
      (colors[fallback] ?? source[fallback])! as Color;

  return {
    for (final (token, level) in [
      ($shadowSm, 0.6),
      ($shadowMd, 1.0),
      ($shadowLg, 1.4),
    ])
      token: [
        if (strength > 0)
          ...switch (shadow.style) {
            .soft => [
              for (final shadow in source[token]! as List<BoxShadow>)
                BoxShadow(
                  color: shadow.color.withValues(
                    alpha: min(1, shadow.color.a * min(strength, 2)),
                  ),
                  offset: shadow.offset * strength,
                  blurRadius: shadow.blurRadius * strength,
                ),
            ],
            .hard => [
              BoxShadow(
                color: color($foreground),
                offset: shadow.offset * level * strength,
              ),
            ],
            .glow => [
              BoxShadow(
                color: color($primary).withValues(alpha: 0.45),
                blurRadius: 16 * level * strength,
              ),
            ],
          },
      ],
  };
}
