import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

/// Espessura da borda de cards, menus e diálogos. Controles têm no mínimo 1.
const $borderWidth = DoubleToken('border-width');

enum AmilCorner {
  /// Arco de círculo.
  rounded,

  /// Curva contínua, como nos ícones do iOS.
  squircle,

  /// Canto cortado em linha reta.
  bevel;

  OutlinedBorder border(BorderRadius radius, [BorderSide side = .none]) =>
      switch (this) {
        .rounded => RoundedRectangleBorder(borderRadius: radius, side: side),
        .squircle => RoundedSuperellipseBorder(
          borderRadius: radius,
          side: side,
        ),
        // Um corte maior que isso encosta no conteúdo.
        .bevel => BeveledRectangleBorder(
          borderRadius: .only(
            topLeft: _cut(radius.topLeft),
            topRight: _cut(radius.topRight),
            bottomLeft: _cut(radius.bottomLeft),
            bottomRight: _cut(radius.bottomRight),
          ),
          side: side,
        ),
      };

  static Radius _cut(Radius radius) => .circular(min(radius.x, 14));
}

enum AmilFill {
  solid,

  /// Clareia do alto para a cor principal, sem perder o contraste do texto.
  gradient,
}

enum AmilShadowStyle { soft, hard, glow }

/// O tipo de sombra. A força vem de `AmilTheme.elevation`.
@immutable
class AmilShadow {
  /// Sombra desfocada comum.
  const AmilShadow.soft()
    : style = .soft,
      offset = .zero,
      light = null,
      dark = null;

  /// Cópia sólida da forma, deslocada e sem desfoque. Sem cor, usa a do texto.
  const AmilShadow.hard({
    this.offset = const Offset(4, 4),
    this.light,
    this.dark,
  }) : style = .hard;

  /// Luz em volta da forma. Sem cor, usa a principal.
  const AmilShadow.glow({this.light, this.dark})
    : style = .glow,
      offset = .zero;

  final AmilShadowStyle style;
  final Offset offset;

  /// Cor em cada tema.
  final Color? light;
  final Color? dark;

  @override
  bool operator ==(Object other) =>
      other is AmilShadow &&
      other.style == style &&
      other.offset == offset &&
      other.light == light &&
      other.dark == dark;

  @override
  int get hashCode => Object.hash(style, offset, light, dark);
}

enum AmilPattern { gradient, dots, grid, lines }

/// Desenho no fundo do app, por cima da cor `background`.
@immutable
class AmilBackground {
  const AmilBackground(
    this.pattern, {
    required this.light,
    required this.dark,
    this.size = 24,
    this.stroke = 1,
  });

  final AmilPattern pattern;

  /// Cores em cada tema. O degradê usa todas, de cima para baixo. Os outros
  /// usam a primeira.
  final List<Color> light;
  final List<Color> dark;

  /// Distância entre as repetições.
  final double size;

  /// Espessura da linha ou diâmetro do ponto.
  final double stroke;

  List<Color> colors(Brightness brightness) =>
      brightness == .light ? light : dark;

  @override
  bool operator ==(Object other) =>
      other is AmilBackground &&
      other.pattern == pattern &&
      listEquals(other.light, light) &&
      listEquals(other.dark, dark) &&
      other.size == size &&
      other.stroke == stroke;

  @override
  int get hashCode => Object.hash(
    pattern,
    Object.hashAll(light),
    Object.hashAll(dark),
    size,
    stroke,
  );
}

/// Peso, espaço e tamanho de um grupo de textos. Nulo mantém o do padrão.
@immutable
class AmilType {
  const AmilType({this.weight, this.letterSpacing, this.scale = 1});

  /// De 100 a 900.
  final int? weight;

  /// Em proporção do tamanho da letra: 0,05 é 5%.
  final double? letterSpacing;

  final double scale;

  TextStyle apply(TextStyle style, {double? scale}) {
    final size = style.fontSize! * (scale ?? this.scale);
    final spacing = letterSpacing;
    return style.copyWith(
      fontSize: size,
      fontWeight: switch (weight) {
        null => null,
        final weight => FontWeight.values[weight ~/ 100 - 1],
      },
      fontVariations: switch (weight) {
        null => null,
        final weight => [FontVariation('wght', weight.toDouble())],
      },
      letterSpacing: spacing == null
          ? style.letterSpacing! * size / style.fontSize!
          : spacing * size,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AmilType &&
      other.weight == weight &&
      other.letterSpacing == letterSpacing &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(weight, letterSpacing, scale);
}

/// [base] com uma cópia sólida dela, deslocada por [offset].
///
/// O contorno externo inclui a cópia, para widgets que recortam pelo contorno
/// não cortarem a sombra.
class HardShadowBorder extends OutlinedBorder {
  HardShadowBorder(this.base, this.offset, this.color) : super(side: base.side);

  final OutlinedBorder base;
  final Offset offset;
  final Color color;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      base.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final face = base.getOuterPath(rect, textDirection: textDirection);
    return offset == .zero
        ? face
        : Path.combine(.union, face, face.shift(offset));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (offset != .zero) {
      final face = base.getOuterPath(rect, textDirection: textDirection);
      canvas.drawPath(
        Path.combine(.difference, face.shift(offset), face),
        Paint()..color = color,
      );
    }
    base.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  HardShadowBorder copyWith({BorderSide? side}) =>
      HardShadowBorder(base.copyWith(side: side), offset, color);

  @override
  ShapeBorder scale(double t) =>
      HardShadowBorder(base.scale(t) as OutlinedBorder, offset * t, color);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is HardShadowBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is HardShadowBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  static ShapeBorder? _lerp(HardShadowBorder a, HardShadowBorder b, double t) =>
      switch (OutlinedBorder.lerp(a.base, b.base, t)) {
        final base? => HardShadowBorder(
          base,
          Offset.lerp(a.offset, b.offset, t)!,
          Color.lerp(a.color, b.color, t)!,
        ),
        null => null,
      };

  @override
  bool operator ==(Object other) =>
      other is HardShadowBorder &&
      other.base == base &&
      other.offset == offset &&
      other.color == color;

  @override
  int get hashCode => Object.hash(base, offset, color);
}

/// Pinta `background` e o desenho de [background] atrás de [child]. Sem desenho,
/// não pinta nada, e a árvore continua igual.
class const BackgroundPaint({
  required final Color color,
  required final Brightness brightness,
  required final AmilBackground? background,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: switch (background) {
      null => null,
      final background => _BackgroundPainter(color, brightness, background),
    },
    child: child,
  );
}

class _BackgroundPainter(
  final Color color,
  final Brightness brightness,
  final AmilBackground background,
) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = color);
    final colors = background.colors(brightness);
    if (colors.isEmpty) return;
    final step = max(background.size, 4.0);
    final paint = Paint()
      ..color = colors.first
      ..strokeWidth = background.stroke;
    void rows() {
      for (var y = step; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }

    canvas.save();
    canvas.clipRect(bounds);
    switch (background.pattern) {
      case .gradient:
        canvas.drawRect(
          bounds,
          Paint()
            ..shader = LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: colors.length == 1 ? [color, colors.first] : colors,
            ).createShader(bounds),
        );
      case .lines:
        rows();
      case .grid:
        rows();
        for (var x = step; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
      case .dots:
        canvas.drawPoints(.points, [
          for (var y = step / 2; y < size.height + step; y += step)
            for (var x = step / 2; x < size.width + step; x += step)
              Offset(x, y),
        ], paint..strokeCap = .round);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.color != color ||
      old.brightness != brightness ||
      old.background != background;
}
