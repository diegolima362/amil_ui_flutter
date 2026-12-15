import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'fonts.dart';

/// O design system em edição. Mude os campos dentro de [update].
class CatalogSettings extends ChangeNotifier {
  Brightness? brightness;
  bool? touch;

  Color? brand;
  Color? secondary;
  AmilVibe vibe = AmilVibe.balanced;
  AmilPalette palette = AmilPalette.tonal;
  AmilBase base = AmilBase.slate;
  AmilContrast? contrast;
  double radius = 8;
  double spacing = 4;
  AmilDensity density = AmilDensity.standard;
  double elevation = 1;
  AmilSurface surface = AmilSurface.adaptive;
  double? controlRadius;
  AmilCorner corner = AmilCorner.rounded;
  double borderWidth = 1;
  AmilShadow shadow = const AmilShadow.soft();
  AmilFill buttonFill = AmilFill.solid;
  AmilBackground? background;
  double? iconWeight;
  AmilType titleType = const AmilType();
  AmilType labelType = const AmilType();
  CatalogFont? font;

  /// Nulo usa [font].
  CatalogFont? titleFont;
  CatalogFont? subtitleFont;

  /// Cores exatas que vieram da paleta pronta. As trocadas à mão valem por cima.
  final Map<ColorToken, Color> presetLight = {};
  final Map<ColorToken, Color> presetDark = {};

  /// Tokens trocados à mão em cada tema.
  final Map<ColorToken, Color> light = {};
  final Map<ColorToken, Color> dark = {};

  /// Últimas cores escolhidas, da mais nova para a mais antiga.
  final List<Color> recent = [];

  AmilTheme get theme => _theme(
    light: {..._presetColors(Brightness.light), ...light},
    dark: {..._presetColors(Brightness.dark), ...dark},
  );

  /// No alto contraste, reforça também as cores da paleta pronta.
  Map<MixToken<Object>, Object> _presetColors(Brightness brightness) {
    final preset = brightness == Brightness.light ? presetLight : presetDark;
    if (preset.isEmpty || contrast != AmilContrast.high) return preset;
    final colors = _theme(light: preset, dark: preset).colors(brightness);
    return {...preset, ...highContrastTokens(colors, brightness)};
  }

  AmilTheme _theme({
    required Map<MixToken<Object>, Object> light,
    required Map<MixToken<Object>, Object> dark,
  }) => AmilTheme(
    brand: brand,
    secondary: secondary,
    palette: palette,
    base: base,
    contrast: contrast,
    radius: radius,
    spacing: spacing,
    elevation: elevation,
    vibe: vibe,
    density: density,
    surface: surface,
    controlRadius: controlRadius,
    corner: corner,
    borderWidth: borderWidth,
    shadow: shadow,
    buttonFill: buttonFill,
    background: background,
    iconWeight: iconWeight,
    titleType: titleType,
    labelType: labelType,
    font: font?.builder,
    titleFont: titleFont?.builder,
    subtitleFont: subtitleFont?.builder,
    light: light,
    dark: dark,
  );

  Map<ColorToken, Color> overrides(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void remember(Color color) => update(() {
    recent
      ..remove(color)
      ..insert(0, color);
    if (recent.length > 8) recent.removeLast();
  });

  /// Trocar a cor do app tira a edição manual, que esconderia a nova cor.
  void clearToken(ColorToken token) {
    for (final colors in [light, dark, presetLight, presetDark]) {
      colors.remove(token);
    }
  }

  /// Escolher outros cinzas ou outra harmonia larga as cores da paleta pronta.
  void clearPreset() {
    presetLight.clear();
    presetDark.clear();
  }

  bool matches(AmilPreset preset) {
    final AmilPreset(:theme) = preset;
    return brand == theme.brand &&
        secondary == theme.secondary &&
        base == theme.base &&
        vibe == theme.vibe &&
        palette == theme.palette &&
        mapEquals(presetLight, _colorsOf(theme.light)) &&
        mapEquals(presetDark, _colorsOf(theme.dark)) &&
        light.isEmpty &&
        dark.isEmpty &&
        radius == theme.radius &&
        controlRadius == theme.controlRadius &&
        corner == theme.corner &&
        borderWidth == theme.borderWidth &&
        spacing == theme.spacing &&
        density == theme.density &&
        elevation == theme.elevation &&
        shadow == theme.shadow &&
        buttonFill == theme.buttonFill &&
        background == theme.background &&
        iconWeight == theme.iconWeight &&
        titleType == theme.titleType &&
        labelType == theme.labelType &&
        font == CatalogFont.of(theme.font) &&
        titleFont == CatalogFont.of(theme.titleFont) &&
        subtitleFont == CatalogFont.of(theme.subtitleFont);
  }

  static Map<ColorToken, Color> _colorsOf(Map<MixToken<Object>, Object> map) =>
      {
        for (final MapEntry(:key, :value) in map.entries)
          if (key is ColorToken && value is Color) key: value,
      };

  void apply(AmilPreset preset) => update(() {
    _applyColors(preset.theme);
    _applyCharacter(preset.theme);
  });

  /// As cores de um tema com a forma e a letra de outro.
  void combine({required AmilPreset colors, required AmilPreset character}) =>
      update(() {
        _applyColors(colors.theme);
        _applyCharacter(character.theme);
      });

  void _applyColors(AmilTheme theme) {
    brand = theme.brand;
    secondary = theme.secondary;
    base = theme.base;
    vibe = theme.vibe;
    palette = theme.palette;
    // O fundo desenhado e a cor da sombra fazem parte da paleta.
    background = theme.background;
    clearPreset();
    presetLight.addAll(_colorsOf(theme.light));
    presetDark.addAll(_colorsOf(theme.dark));
    light.clear();
    dark.clear();
  }

  void _applyCharacter(AmilTheme theme) {
    radius = theme.radius;
    controlRadius = theme.controlRadius;
    corner = theme.corner;
    borderWidth = theme.borderWidth;
    spacing = theme.spacing;
    density = theme.density;
    elevation = theme.elevation;
    shadow = theme.shadow;
    buttonFill = theme.buttonFill;
    iconWeight = theme.iconWeight;
    titleType = theme.titleType;
    labelType = theme.labelType;
    font = CatalogFont.of(theme.font);
    titleFont = CatalogFont.of(theme.titleFont);
    subtitleFont = CatalogFont.of(theme.subtitleFont);
  }

  void reset() => update(() {
    brightness = null;
    touch = null;
    contrast = null;
    surface = AmilSurface.adaptive;
    _applyColors(const AmilTheme());
    _applyCharacter(const AmilTheme());
  });

  static CatalogSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

class SettingsScope extends InheritedNotifier<CatalogSettings> {
  const SettingsScope({
    required CatalogSettings settings,
    required super.child,
    super.key,
  }) : super(notifier: settings);
}

/// O `AmilScope` com o design system em edição.
class CatalogTheme extends StatelessWidget {
  const CatalogTheme({
    required this.child,
    this.touch,
    this.platform,
    super.key,
  });

  /// Usado quando a pessoa não escolheu um tamanho.
  final bool? touch;
  final TargetPlatform? platform;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    return AmilScope(
      theme: settings.theme,
      brightness: settings.brightness,
      touch: settings.touch ?? touch,
      platform: platform,
      child: child,
    );
  }
}
