import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'tokens.g.dart';

/// Escala os espaços para que `space-1` valha [unit].
Map<MixToken<Object>, Object> spacingTokens(double unit) {
  assert(unit > 0, 'O espaçamento precisa ser maior que zero.');
  final scale = unit / (sharedTokens[$space1]! as double);
  return {
    for (final token in [
      $space1,
      $space2,
      $space3,
      $space4,
      $space5,
      $space6,
      $space8,
      $space10,
      $space12,
      $space16,
    ])
      token: (sharedTokens[token]! as double) * scale,
  };
}

extension AmilSpacing on BuildContext {
  /// [steps] vezes a unidade de espaço do tema, que por padrão é 4 px.
  ///
  /// `context.space(5)` equivale ao `p-5` do Tailwind.
  double space(num steps) => $space1.resolve(this) * steps;
}
