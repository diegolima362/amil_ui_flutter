import 'dart:math';

import 'package:flutter/widgets.dart';

double contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}

/// Escurece [start] no tema claro, ou clareia no escuro, até ter contraste
/// [ratio] com todas as [surfaces].
Color readable(
  Oklch start,
  Iterable<Color> surfaces,
  double ratio,
  Brightness brightness,
) {
  final step = brightness == .light ? -0.01 : 0.01;
  var candidate = start;
  while ((brightness == .light ? candidate.l > 0 : candidate.l < 1) &&
      surfaces.any((s) => contrastRatio(candidate.toColor(), s) < ratio)) {
    candidate = Oklch(candidate.l + step, candidate.c, candidate.h);
  }
  return candidate.toColor();
}

class const Oklch(final double l, final double c, final double h) {
  factory Oklch.fromColor(Color color) {
    double linear(double v) =>
        v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
    double root(double v) => pow(v, 1 / 3).toDouble();
    final r = linear(color.r);
    final g = linear(color.g);
    final b = linear(color.b);
    final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    final x = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    final y = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return Oklch(
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      sqrt(x * x + y * y),
      atan2(y, x),
    );
  }

  factory Oklch.fromDegrees(double l, double c, double degrees) =>
      Oklch(l, c, degrees * pi / 180);

  double get degrees => c < 0.0005 ? 0 : h * 180 / pi % 360;

  (double, double, double) _linear(double chroma) {
    final a = chroma * cos(h);
    final b = chroma * sin(h);
    final x = pow(l + 0.3963377774 * a + 0.2158037573 * b, 3);
    final y = pow(l - 0.1055613458 * a - 0.0638541728 * b, 3);
    final z = pow(l - 0.0894841775 * a - 1.2914855480 * b, 3);
    return (
      4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z,
      -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z,
      -0.0041960863 * x - 0.7034186147 * y + 1.7076147010 * z,
    );
  }

  /// Fora do sRGB, reduz o croma e mantém luz e matiz.
  Color toColor() {
    bool fits(double chroma) {
      final (r, g, b) = _linear(chroma);
      return [r, g, b].every((v) => v >= -0.0001 && v <= 1.0001);
    }

    var chroma = c;
    if (!fits(chroma)) {
      var low = 0.0;
      var high = c;
      for (var i = 0; i < 24; i++) {
        final middle = (low + high) / 2;
        if (fits(middle)) {
          low = middle;
        } else {
          high = middle;
        }
      }
      chroma = low;
    }
    int channel(double v) {
      final x = v.clamp(0.0, 1.0);
      return (255 *
              (x <= 0.0031308 ? 12.92 * x : 1.055 * pow(x, 1 / 2.4) - 0.055))
          .round();
    }

    final (r, g, b) = _linear(chroma);
    return Color.fromARGB(255, channel(r), channel(g), channel(b));
  }
}
