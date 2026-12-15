import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'base.dart';
import 'components/glass.dart';
import 'brand.dart';
import 'character.dart';
import 'contrast.dart';
import 'density.dart';
import 'elevation.dart';
import 'palette.dart';
import 'radius.dart';
import 'spacing.dart';
import 'tokens.g.dart';
import 'vibe.dart';

/// Aplica uma fonte a um estilo. As funções do `google_fonts` têm este formato.
typedef AmilFont = TextStyle Function({TextStyle? textStyle});

/// Os tokens e as configurações de um app.
///
/// Fica num arquivo Dart do app, que é a fonte do estilo dele. [light] e [dark]
/// guardam o valor de cada token e valem por cima do que [brand], [secondary],
/// [palette], [base] e [elevation] calculam. O que faltar usa o padrão.
class AmilTheme {
  const AmilTheme({
    this.brand,
    this.secondary,
    this.vibe = AmilVibe.balanced,
    this.palette = AmilPalette.tonal,
    this.base = AmilBase.slate,
    this.contrast,
    this.radius = 8,
    this.controlRadius,
    this.corner = AmilCorner.rounded,
    this.borderWidth = 1,
    this.spacing = 4,
    this.density = AmilDensity.standard,
    this.elevation = 1,
    this.shadow = const AmilShadow.soft(),
    this.buttonFill = AmilFill.solid,
    this.background,
    this.iconWeight,
    this.surface = AmilSurface.adaptive,
    this.font,
    this.titleFont,
    this.subtitleFont,
    this.titleType = const AmilType(),
    this.labelType = const AmilType(),
    this.text = const {},
    this.sizes = const {},
    this.light = const {},
    this.dark = const {},
  });

  /// Cor principal. Sem valor, é o azul.
  final Color? brand;

  /// Cor do botão secundário. Sem valor, sai da principal conforme [palette].
  final Color? secondary;

  /// Como a cor principal se espalha por fundos, seleção e gráficos.
  final AmilVibe vibe;

  /// Como seleção, link, foco e gráficos saem da cor principal. Fora de
  /// [AmilPalette.tonal], vale por cima do [vibe].
  final AmilPalette palette;

  /// Tom dos cinzas.
  final AmilBase base;

  /// Sem valor, segue o ajuste de alto contraste do sistema.
  final AmilContrast? contrast;

  /// Raio de botões e campos, o token `radius-md`. Os outros mudam na mesma
  /// proporção. Zero deixa os cantos retos.
  final double radius;

  /// Raio só de botões, campos e chips, quando é diferente do resto. Um valor
  /// alto, como 999, dá o formato de pílula.
  final double? controlRadius;

  /// O desenho dos cantos.
  final AmilCorner corner;

  /// Espessura da borda de cards, menus e diálogos, de 0 a 3. Os controles têm
  /// no mínimo 1, para o contorno não sumir.
  final double borderWidth;

  /// Unidade de espaço, em pixels. Margens e espaços internos são múltiplos
  /// dela. A altura dos controles não muda.
  final double spacing;

  /// Compacta ou espaçosa. Multiplica [spacing] e muda a altura dos controles.
  final AmilDensity density;

  /// Força das sombras, em geral de 0 a 4. Zero deixa tudo plano, só com bordas.
  final double elevation;

  /// Sombra suave, dura ou em brilho.
  final AmilShadow shadow;

  /// Preenchimento do botão principal.
  final AmilFill buttonFill;

  /// Desenho no fundo do app. Sem valor, é liso. No alto contraste, também.
  final AmilBackground? background;

  /// Peso dos ícones, de 100 a 700. Só vale em fontes variáveis, como a
  /// Material Symbols.
  final double? iconWeight;

  /// Vidro ou sólido na navegação e nos painéis flutuantes. No alto contraste,
  /// é sempre sólido.
  final AmilSurface surface;

  /// Fonte do app, como `GoogleFonts.inter`. Sem valor, é a Public Sans.
  final AmilFont? font;

  /// Fonte de `display`, `title` e `heading`. Sem valor, usa [font].
  final AmilFont? titleFont;

  /// Fonte de `subheading`. Sem valor, usa [font].
  final AmilFont? subtitleFont;

  /// Peso, espaço e escala de `display`, `title` e `heading`.
  final AmilType titleType;

  /// Peso, espaço e escala de `label`, o texto dos botões.
  final AmilType labelType;

  /// O que muda em cada estilo de texto. O resto vem do padrão.
  final Map<TextStyleToken, TextStyle> text;

  /// Altura de controle e alvo de toque.
  final Map<DoubleToken, double> sizes;

  final Map<MixToken<Object>, Object> light;
  final Map<MixToken<Object>, Object> dark;

  /// Cores e sombras prontas para [brightness].
  ///
  /// [systemHighContrast] é o ajuste do aparelho. Ele vale por cima de [light] e
  /// [dark]. Já [AmilContrast.high] fixado no tema respeita esses valores.
  Map<MixToken<Object>, Object> colors(
    Brightness brightness, {
    bool systemHighContrast = false,
  }) {
    final overrides = brightness == .light ? light : dark;
    final tokens = <MixToken<Object>, Object>{
      ...(brightness == .light ? lightTokens : darkTokens),
      ...baseTokens(base, brightness),
    };
    tokens.addAll(
      vibeSurfaceTokens(vibe, brand ?? tokens[$primary]! as Color, brightness),
    );
    if (brand case final brand?) {
      tokens.addAll(brandTokens(brand, brightness, base: tokens));
    }
    if (brand != null || palette != .tonal) {
      tokens.addAll(
        paletteTokens(tokens[$primary]! as Color, palette, brightness, tokens),
      );
    }
    if (palette == .tonal) {
      tokens.addAll(
        vibeAccentTokens(vibe, tokens[$primary]! as Color, brightness),
      );
    }
    if (vibe != .balanced) tokens.addAll(readableTokens(tokens, brightness));
    if (secondary case final secondary?) {
      tokens.addAll(secondaryTokens(secondary));
    }
    tokens.addAll(
      elevationTokens(
        elevation,
        brightness,
        shadow: shadow,
        colors: {...tokens, ...overrides},
      ),
    );
    if (contrast == .high) {
      tokens.addAll(highContrastTokens(tokens, brightness));
    }
    tokens.addAll(overrides);
    if (contrast == null && systemHighContrast) {
      tokens.addAll(highContrastTokens(tokens, brightness));
    }
    return tokens;
  }

  AmilFont? _fontOf(MixToken<Object> token) {
    if (token == $subheading) return subtitleFont ?? font;
    final isTitle = token == $display || token == $title || token == $heading;
    return isTitle ? titleFont ?? font : font;
  }

  TextStyle _typed(MixToken<Object> token, TextStyle style) {
    if (token == $display || token == $title) return titleType.apply(style);
    // O título de card cresce menos, porque divide espaço com o conteúdo.
    if (token == $heading) {
      return titleType.apply(style, scale: sqrt(titleType.scale));
    }
    return token == $label ? labelType.apply(style) : style;
  }

  /// Tipografia, espaço, raio e tamanho, iguais nos dois temas.
  Map<MixToken<Object>, Object> get shared => {
    ...sharedTokens,
    for (final MapEntry(key: token, value: style) in sharedTokens.entries)
      if (style is TextStyle)
        token: () {
          final merged = _typed(token, style).merge(text[token]);
          return _fontOf(token)?.call(textStyle: merged) ?? merged;
        }(),
    ...density.sizes,
    ...sizes,
    ...radiusTokens(radius),
    if (controlRadius case final radius?) $radiusMd: Radius.circular(radius),
    $borderWidth: borderWidth,
    ...spacingTokens(spacing * density.space),
  };
}
