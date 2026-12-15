import 'package:mix/mix.dart';

import 'tokens.g.dart';

/// Quanto conteúdo cabe na tela.
enum AmilDensity {
  /// Menos espaço e controles mais baixos, para tabelas e painéis.
  compact(space: 0.75, mouse: 36, touch: 48),
  standard(space: 1, mouse: 40, touch: 48),

  /// Mais espaço e controles mais altos.
  spacious(space: 1.3, mouse: 48, touch: 56);

  const AmilDensity({
    required this.space,
    required this._mouse,
    required this._touch,
  });

  /// Multiplica `AmilTheme.spacing`.
  final double space;
  final double _mouse;

  /// Nunca menor que 48, o alvo de toque mínimo do Android.
  final double _touch;

  Map<DoubleToken, double> get sizes => {
    $controlMd: _mouse,
    $controlLg: _touch,
  };
}
