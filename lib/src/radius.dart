import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'tokens.g.dart';

/// Escala os raios do tema para que `radius-md` valha [radius].
Map<MixToken<Object>, Object> radiusTokens(double radius) {
  assert(radius >= 0, 'O raio não pode ser negativo.');
  double value(RadiusToken token) => (sharedTokens[token]! as Radius).x;
  final scale = radius / value($radiusMd);
  return {
    for (final token in [
      $radiusXs,
      $radiusSm,
      $radiusMd,
      $radiusLg,
      $radiusXl,
      $radius2xl,
    ])
      token: Radius.circular(value(token) * scale),
  };
}
