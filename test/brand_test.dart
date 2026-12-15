import 'dart:convert';
import 'dart:io';

import 'package:amil_ui/src/brand.dart';
import 'package:amil_ui/src/oklch.dart';
import 'package:amil_ui/src/tokens.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mix/mix.dart';

void main() {
  final fixture = jsonDecode(
    File('test/brand_fixture.json').readAsStringSync(),
  ) as List<dynamic>;
  Color parse(String hex) =>
      Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
  final brands = [for (final sample in fixture) parse(sample['brand'])];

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

  test('dá as mesmas cores que o React', () {
    for (final sample in fixture) {
      for (final brightness in Brightness.values) {
        final tokens = brandTokens(parse(sample['brand']), brightness);
        final expected = sample[brightness.name] as Map<String, dynamic>;
        expect(tokens.length, expected.length);
        for (final MapEntry(:key, :value) in tokens.entries) {
          expect(
            value,
            parse(expected[key.name]),
            reason: '${key.name} com ${sample['brand']} em ${brightness.name}',
          );
        }
      }
    }
  });

  test('a cor informada é usada sem alteração', () {
    const brand = Color(0xFF0F766E);
    expect(brandTokens(brand, .light)[$primary], brand);
    expect(brandTokens(brand, .dark)[$primary], brand);
  });
}
