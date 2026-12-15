import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'oklch.dart';
import 'tokens.g.dart';

enum AmilContrast {
  /// 4,5:1 em texto e 3:1 em contorno de controle.
  standard,

  /// 7:1 em texto, 4,5:1 em contorno de controle e 3:1 em divisória.
  high,
}

/// Reforça textos, bordas e foco de [tokens] para o modo de alto contraste.
///
/// `primary` continua a cor exata do app, então o texto sobre ela fica no
/// mínimo de 4,5:1.
Map<MixToken<Object>, Object> highContrastTokens(
  Map<MixToken<Object>, Object> tokens,
  Brightness brightness,
) {
  Color color(ColorToken token) => tokens[token]! as Color;
  Map<MixToken<Object>, Object> reinforce(
    List<ColorToken> targets,
    List<ColorToken> surfaces,
    double ratio,
  ) => {
    for (final token in targets)
      token: readable(
        Oklch.fromColor(color(token)),
        surfaces.map(color),
        ratio,
        brightness,
      ),
  };

  const surfaces = [$background, $card, $popover, $sidebar, $muted];
  return {
    ...reinforce([$mutedForeground], [...surfaces, $accent], 7),
    ...reinforce([$link, $success, $warning, $destructive, $info], surfaces, 7),
    for (final (foreground, soft) in [
      ($primarySoftForeground, $primarySoft),
      ($successSoftForeground, $successSoft),
      ($warningSoftForeground, $warningSoft),
      ($destructiveSoftForeground, $destructiveSoft),
      ($infoSoftForeground, $infoSoft),
    ])
      ...reinforce([foreground], [soft], 7),
    ...reinforce([$input, $ring, $primaryBorder], surfaces, 4.5),
    ...reinforce([$border], surfaces, 3),
  };
}
