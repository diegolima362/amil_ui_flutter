import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Brightness? brightness,
    Brightness platformBrightness = .light,
    bool? touch,
    bool disableAnimations = false,
    AmilScope Function(Widget child)? scope,
  }) async {
    late BuildContext result;
    final child = Builder(
      builder: (context) {
        result = context;
        return const SizedBox();
      },
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          platformBrightness: platformBrightness,
          disableAnimations: disableAnimations,
        ),
        child: Directionality(
          textDirection: .ltr,
          child:
              scope?.call(child) ??
              AmilScope(brightness: brightness, touch: touch, child: child),
        ),
      ),
    );
    return result;
  }

  testWidgets('segue o tema do sistema e aceita um tema fixo', (tester) async {
    final light = $background.resolve(await pump(tester));
    final dark = $background.resolve(
      await pump(tester, platformBrightness: .dark),
    );
    expect(dark, isNot(light));
    expect(
      $background.resolve(
        await pump(tester, platformBrightness: .dark, brightness: .light),
      ),
      light,
    );
  });

  testWidgets('a margem acompanha a largura da tela', (tester) async {
    for (final (width, gutter) in [
      (320.0, 16.0),
      (767.0, 16.0),
      (768.0, 24.0),
      (1024.0, 32.0),
    ]) {
      final context = await pump(tester, size: Size(width, 800));
      expect($gutter.resolve(context), gutter, reason: 'largura $width');
    }
  });

  testWidgets('toque aumenta controle e texto', (tester) async {
    final touch = await pump(tester, touch: true);
    expect($control.resolve(touch), 48);
    expect($bodyDefault.resolve(touch).fontSize, 16);
    final pointer = await pump(tester, touch: false);
    expect($control.resolve(pointer), 40);
    expect($bodyDefault.resolve(pointer).fontSize, 14);
  });

  testWidgets('movimento reduzido zera as durações', (tester) async {
    expect($durationFast.resolve(await pump(tester)), Durations.fast);
    expect(
      $durationFast.resolve(await pump(tester, disableAnimations: true)),
      Duration.zero,
    );
  });

  testWidgets('o raio escala em proporção e aceita cantos retos', (
    tester,
  ) async {
    AmilScope build(Widget child, double radius) => AmilScope(
      theme: AmilTheme(radius: radius),
      child: child,
    );
    final round = await pump(tester, scope: (c) => build(c, 16));
    expect($radiusMd.resolve(round).x, 16);
    expect($radiusXl.resolve(round).x, 32);
    final square = await pump(tester, scope: (c) => build(c, 0));
    expect($radiusXl.resolve(square).x, 0);
    expect($radiusFull.resolve(square).x, 999);
  });

  testWidgets('o app troca a cor de marca por tema', (tester) async {
    const brand = Color(0xFF0F766E);
    AmilScope build(Widget child, Brightness brightness) => AmilScope(
      brightness: brightness,
      theme: AmilTheme(light: {$primary: brand}),
      child: child,
    );
    expect(
      $primary.resolve(await pump(tester, scope: (c) => build(c, .light))),
      brand,
    );
    expect(
      $primary.resolve(await pump(tester, scope: (c) => build(c, .dark))),
      isNot(brand),
    );
  });
}
