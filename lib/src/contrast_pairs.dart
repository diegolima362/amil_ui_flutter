import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'oklch.dart';
import 'tokens.g.dart';

typedef ContrastIssue = ({
  ColorToken foreground,
  ColorToken surface,
  double ratio,
  double minimum,
});

const _surfaces = [$background, $card, $popover, $sidebar, $muted];

/// Cada cor, o fundo em que ela aparece e o contraste mínimo entre as duas.
final contrastPairs = <(ColorToken, ColorToken, double)>[
  for (final surface in [..._surfaces, $accent]) ...[
    ($foreground, surface, 4.5),
    ($mutedForeground, surface, 4.5),
  ],
  for (final surface in _surfaces)
    for (final token in [$link, $success, $warning, $destructive, $info])
      (token, surface, 4.5),
  ($primaryForeground, $primary, 4.5),
  ($secondaryForeground, $secondary, 4.5),
  ($primarySoftForeground, $primarySoft, 4.5),
  ($successForeground, $success, 4.5),
  ($successSoftForeground, $successSoft, 4.5),
  ($warningForeground, $warning, 4.5),
  ($warningSoftForeground, $warningSoft, 4.5),
  ($destructiveForeground, $destructive, 4.5),
  ($destructiveSoftForeground, $destructiveSoft, 4.5),
  ($infoForeground, $info, 4.5),
  ($infoSoftForeground, $infoSoft, 4.5),
  for (final surface in [$background, $card, $popover])
    for (final token in [$input, $ring, $primaryBorder]) (token, surface, 3),
];

/// Os pares de [tokens] que ficaram abaixo do mínimo.
List<ContrastIssue> contrastIssues(Map<MixToken<Object>, Object> tokens) => [
  for (final (foreground, surface, minimum) in contrastPairs)
    if (contrastRatio(tokens[foreground]! as Color, tokens[surface]! as Color)
        case final ratio when ratio < minimum)
      (
        foreground: foreground,
        surface: surface,
        ratio: ratio,
        minimum: minimum,
      ),
];

/// O par em que [token] fica mais perto do mínimo, ou mais abaixo dele.
/// Nulo quando o token não tem mínimo.
ContrastIssue? worstContrast(
  ColorToken token,
  Map<MixToken<Object>, Object> tokens,
) {
  ContrastIssue? worst;
  for (final (foreground, surface, minimum) in contrastPairs) {
    if (token != foreground && token != surface) continue;
    final ratio = contrastRatio(
      tokens[foreground]! as Color,
      tokens[surface]! as Color,
    );
    if (worst == null || ratio / minimum < worst.ratio / worst.minimum) {
      worst = (
        foreground: foreground,
        surface: surface,
        ratio: ratio,
        minimum: minimum,
      );
    }
  }
  return worst;
}
