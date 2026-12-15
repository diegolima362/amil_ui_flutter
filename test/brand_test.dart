import 'package:amil_ui/src/brand.dart';
import 'package:amil_ui/src/oklch.dart';
import 'package:amil_ui/src/tokens.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mix/mix.dart';

void main() {
  // 24 matizes em 5 luzes, mais preto, cinza e branco.
  final brands = [
    for (var hue = 0.0; hue < 360; hue += 15)
      for (final light in [0.1, 0.35, 0.5, 0.7, 0.9])
        HSLColor.fromAHSL(1, hue, 0.9, light).toColor(),
    const Color(0xFF000000),
    const Color(0xFF808080),
    const Color(0xFFFFFFFF),
  ];

  for (final brightness in Brightness.values) {
    test('qualquer cor mantém o contraste no tema ${brightness.name}', () {
      final base = brightness == .light ? lightTokens : darkTokens;
      for (final brand in brands) {
        final tokens = {...base, ...brandTokens(brand, brightness)};
        void check(ColorToken fg, ColorToken bg, double min) => expect(
          contrastRatio(tokens[fg]! as Color, tokens[bg]! as Color),
          greaterThanOrEqualTo(min),
          reason: '${fg.name} em ${bg.name} com $brand',
        );
        check($primaryForeground, $primary, 4.5);
        check($primaryForeground, $primaryHover, 4.5);
        check($primarySoftForeground, $primarySoft, 4.5);
        for (final surface in [$background, $sidebar, $card, $popover]) {
          check($primaryBorder, surface, 3);
        }
        for (final surface in [$background, $card, $popover, $muted]) {
          check($link, surface, 4.5);
          check($ring, surface, 3);
        }
      }
    });
  }

  test('a cor informada é usada sem alteração', () {
    const brand = Color(0xFF0F766E);
    expect(brandTokens(brand, .light)[$primary], brand);
    expect(brandTokens(brand, .dark)[$primary], brand);
  });
}
