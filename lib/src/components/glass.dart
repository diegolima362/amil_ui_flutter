import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart'
    show Material, MaterialType, Theme, ThemeExtension;
import 'package:mix/mix.dart' show ColorToken;

import '../character.dart';
import '../oklch.dart';
import '../tokens.g.dart';

enum AmilSurface {
  /// [glass] no iOS e [solid] nas outras plataformas.
  adaptive,

  /// Fundos opacos.
  solid,

  /// Barra de navegação e [AmilGlass] translúcidos, com o fundo desfocado.
  glass,
}

/// Leva a superfície e o canto do `AmilScope` até os componentes.
class const AmilSurfaceStyle(
  final AmilSurface surface, [
  final AmilCorner corner = .rounded,
]) extends ThemeExtension<AmilSurfaceStyle> {
  static AmilCorner cornerOf(BuildContext context) =>
      Theme.of(context).extension<AmilSurfaceStyle>()?.corner ?? .rounded;

  static bool isGlass(BuildContext context) =>
      Theme.of(context).extension<AmilSurfaceStyle>()?.surface == .glass;

  @override
  AmilSurfaceStyle copyWith({AmilSurface? surface, AmilCorner? corner}) =>
      AmilSurfaceStyle(surface ?? this.surface, corner ?? this.corner);

  @override
  AmilSurfaceStyle lerp(AmilSurfaceStyle? other, double t) =>
      t < 0.5 ? this : other ?? this;
}

/// A menor opacidade de [surface] em que todos os [texts] têm 4,5:1, com branco
/// ou preto passando por trás.
double glassOpacity(Color surface, List<Color> texts) {
  for (var step = 30; step < 100; step++) {
    final readable = [const Color(0xFFFFFFFF), const Color(0xFF000000)].every((
      behind,
    ) {
      final mixed = Color.alphaBlend(
        surface.withValues(alpha: step / 100),
        behind,
      );
      // A folga cobre o brilho desenhado por cima.
      return texts.every((text) => contrastRatio(text, mixed) >= 4.8);
    });
    if (readable) return step / 100;
  }
  return 1;
}

/// Painel flutuante no estilo de superfície do tema: vidro ou sólido.
///
/// O vidro só deixa passar o que mantém [texts] legível. Passe só as cores que
/// o conteúdo usa, porque texto mais claro pede um vidro mais opaco.
class const AmilGlass({
  required final Widget child,
  required final BorderRadius borderRadius,
  final List<ColorToken> texts = const [$foreground, $mutedForeground],
  super.key,
}) extends StatefulWidget {
  @override
  State<AmilGlass> createState() => _AmilGlassState();
}

class _AmilGlassState extends State<AmilGlass> {
  /// O vidro monta outra árvore no escuro ou sem sombra. A chave mantém a
  /// rolagem e os campos do conteúdo quando o tema muda.
  final _content = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final AmilGlass(:borderRadius, :texts, :child) = widget;
    final glass = AmilSurfaceStyle.isGlass(context);
    final surface = $popover.resolve(context);
    final content = Material(
      key: _content,
      type: MaterialType.transparency,
      child: child,
    );
    final shadows = $shadowMd.resolve(context);
    if (!glass) {
      final shape = AmilSurfaceStyle.cornerOf(context)
          .border(borderRadius, switch ($borderWidth.resolve(context)) {
            0 => .none,
            final width => BorderSide(
              color: $border.resolve(context),
              width: width,
            ),
          });
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: surface,
          shape: shape,
          shadows: shadows,
        ),
        // A borda vai por cima, para o conteúdo não cobrir.
        child: DecoratedBox(
          position: .foreground,
          decoration: ShapeDecoration(shape: shape),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape),
            child: content,
          ),
        ),
      );
    }

    return GlassTheme(
      data: GlassThemeData(brightness: Theme.of(context).brightness),
      child: GlassContainer(
        useOwnLayer: true,
        quality: .premium,
        clipBehavior: .antiAlias,
        shape: _shape(borderRadius),
        settings: glassSettings(context, texts),
        child: content,
      ),
    );
  }
}

LiquidShape _shape(BorderRadius radius) => radius.bottomLeft == .zero
    ? LiquidVerticalRoundedSuperellipse(
        topRadius: radius.topLeft.x,
        bottomRadius: 0,
      )
    : LiquidRoundedSuperellipse(borderRadius: radius.topLeft.x);

/// Vidro tingido com a cor de superfície do tema, no mínimo que lê [texts].
LiquidGlassSettings glassSettings(
  BuildContext context,
  List<ColorToken> texts,
) {
  final surface = $popover.resolve(context);
  return LiquidGlassSettings(
    glassColor: surface.withValues(
      alpha: glassOpacity(surface, [
        for (final text in texts) text.resolve(context),
      ]),
    ),
    thickness: 30,
    blur: 14,
    refractiveIndex: 1.2,
    lightIntensity: 0.7,
    saturation: 1.5,
    shadow: $shadowMd.resolve(context),
  );
}
