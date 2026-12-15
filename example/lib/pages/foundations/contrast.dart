import 'dart:math';

import 'package:flutter/widgets.dart';

/// Contraste WCAG entre duas cores opacas, de 1 a 21.
double contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}

/// Arredonda para baixo, para 4,49 não aparecer como 4,5.
String formatRatio(double ratio) =>
    '${((ratio * 10).floor() / 10).toStringAsFixed(1)}:1';
