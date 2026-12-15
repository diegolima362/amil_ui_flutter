import 'package:flutter/widgets.dart';

import 'tokens.g.dart';

/// Faixa de largura da tela, com os mesmos cortes `md` e `lg` do Tailwind.
enum AdaptiveSize {
  compact(Gutters.compact),
  medium(Gutters.medium),
  expanded(Gutters.expanded);

  const AdaptiveSize(this.gutter);

  final double gutter;

  static AdaptiveSize fromWidth(double width) => switch (width) {
    < Breakpoints.md => compact,
    < Breakpoints.lg => medium,
    _ => expanded,
  };

  static AdaptiveSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}
