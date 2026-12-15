import 'dart:io';

import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:amil_ui/themes.dart';
import 'package:amil_ui_example/catalog/catalog_app.dart';
import 'package:amil_ui_example/catalog/color_picker.dart';
import 'package:amil_ui_example/catalog/fonts.dart';
import 'package:amil_ui_example/catalog/saved_settings.dart';
import 'package:amil_ui_example/catalog/settings.dart';
import 'package:amil_ui_example/catalog/swatches.dart';
import 'package:amil_ui_example/catalog/theme_code.dart';
import 'package:amil_ui_example/entries.dart';
import 'package:amil_ui_example/pages/create/controls.dart';
import 'package:amil_ui_example/pages/create/demo_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    double width = 320,
    double scale = 2,
    Brightness brightness = Brightness.light,
    CatalogSettings? settings,
  }) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SettingsScope(
        settings: settings ?? CatalogSettings(),
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: AmilScope(
              brightness: brightness,
              touch: true,
              child: child!,
            ),
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  for (final entry in entries) {
    for (final example in entry.examples) {
      testWidgets('${example.file} cabe em 320 px com texto em escala 2', (
        tester,
      ) async {
        expect(File('lib/examples/${example.file}').existsSync(), isTrue);
        for (final brightness in Brightness.values) {
          await pump(
            tester,
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(child: example.child),
            ),
            brightness: brightness,
          );
        }
      });
    }
  }

  final routes = [
    '/components',
    '/foundations',
    '/create',
    '/gallery',
    for (final entry in entries) '/components/${entry.id}',
  ];
  for (final size in const [
    Size(320, 568),
    Size(375, 812),
    Size(667, 375),
    Size(768, 1024),
    Size(1024, 768),
    Size(1440, 900),
    Size(2560, 1300),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'toda página cabe em ${size.width.toInt()}x${size.height.toInt()}, texto x$scale',
        (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          for (final route in routes) {
            await tester.pumpWidget(
              CatalogApp(key: ValueKey(route), initialLocation: route),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(tester.takeException(), isNull, reason: route);
          }
        },
      );
    }
  }

  testWidgets('no celular, os controles abrem em folha e mudam o tema', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CatalogApp());
    await tester.pumpAndSettle();
    expect(find.text('Primary'), findsNothing);
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Presets')).dy, greaterThan(812 * 0.35));
    // Nada cobre a folha, nem a barra de navegação.
    expect(find.text('Components').hitTestable(), findsNothing);
    await tester.tap(find.text('Sunset'));
    await tester.pumpAndSettle();
    ThemeData theme() => Theme.of(tester.element(find.text('Visits').first));
    expect(theme().colorScheme.primary, const Color(0xFFC2410C));
    await tester.tapAt(const Offset(180, 200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Preview dark theme'));
    await tester.pumpAndSettle();
    expect(theme().brightness, Brightness.dark);
  });

  for (final size in const [Size(375, 812), Size(1280, 900)]) {
    testWidgets(
      'demo em cada aparelho, na janela de ${size.width.toInt()} px',
      (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const CatalogApp());
        await tester.pumpAndSettle();
        for (final (icon, sidePanel) in [
          (Symbols.smartphone_rounded, false),
          (Symbols.tablet_mac_rounded, true),
          (Symbols.desktop_windows_rounded, true),
        ]) {
          await tester.tap(find.byIcon(icon));
          await tester.pumpAndSettle();
          final demo = find.byType(DemoApp);
          final home = find
              .descendant(of: demo, matching: find.text('Home'))
              .first;
          expect(
            tester.getCenter(home).dy < tester.getCenter(demo).dy,
            sidePanel,
          );
          expect(tester.getRect(demo).left, greaterThanOrEqualTo(0));
          expect(tester.getRect(demo).right, lessThanOrEqualTo(size.width));
          for (final icon in [
            Symbols.calendar_month_rounded,
            Symbols.settings_rounded,
            Symbols.home_rounded,
          ]) {
            await tester.tap(
              find.descendant(of: demo, matching: find.byIcon(icon)).first,
            );
            await tester.pumpAndSettle();
          }
        }
      },
    );
  }

  Future<CatalogSettings> pumpPanel(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(340, 5000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = CatalogSettings()..brightness = Brightness.light;
    await tester.pumpWidget(
      SettingsScope(
        settings: settings,
        child: MaterialApp(
          builder: (_, child) => CatalogTheme(child: child!),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return settings;
  }

  testWidgets('editar um token muda só o tema em uso, e dá para voltar', (
    tester,
  ) async {
    final settings = await pumpPanel(tester, const CreateControls());
    await tester.tap(find.text('Colors'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tokens'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Hex'), '#808080');
    await tester.pumpAndSettle();
    expect(settings.light, {$background: const Color(0xFF808080)});
    expect(settings.dark, isEmpty);
    expect(find.textContaining('below minimum'), findsOneWidget);
    expect(find.text('1 changed'), findsOneWidget);
    await tester.tap(find.text('Reset background'));
    await tester.pumpAndSettle();
    expect(settings.light, isEmpty);
    expect(find.textContaining('below minimum'), findsNothing);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Hex'), '#101010');
    await tester.pumpAndSettle();
    expect(settings.light, isEmpty);
    expect(settings.dark, {$background: const Color(0xFF101010)});
  });

  testWidgets('no celular, o vidro vale para a barra e para a folha', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = CatalogSettings()..surface = AmilSurface.glass;
    await tester.pumpWidget(CatalogApp(settings: settings));
    await tester.pumpAndSettle();
    bool glass(Finder finder) =>
        AmilSurfaceStyle.isGlass(tester.element(finder));
    expect(glass(find.byType(AmilNavigation)), isTrue);
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();
    expect(glass(find.byType(AmilGlass)), isTrue);
    expect(themeFile(settings), contains('surface: AmilSurface.glass'));
  });

  testWidgets('a demo alterna entre iOS e Android', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(CatalogApp(settings: CatalogSettings()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobile'));
    await tester.pumpAndSettle();
    BuildContext demo() => tester.element(find.byType(DemoApp));
    expect(AmilSurfaceStyle.isGlass(demo()), isTrue);
    await tester.tap(find.text('Android'));
    await tester.pumpAndSettle();
    expect(AmilSurfaceStyle.isGlass(demo()), isFalse);
    expect(Theme.of(demo()).platform, TargetPlatform.android);
    await tester.tap(find.text('Desktop'));
    await tester.pumpAndSettle();
    expect(find.text('Android'), findsNothing);
  });

  testWidgets('o painel segue o espaço e as fontes do tema', (tester) async {
    final settings = await pumpPanel(tester, const CreateControls());
    double gap() =>
        tester.getTopLeft(find.text('Open gallery')).dy -
        tester.getBottomLeft(find.text(amilPresets.last.name)).dy;
    final before = gap();
    settings.update(
      () => settings
        ..spacing = 6
        ..titleFont = CatalogFont.lora
        ..subtitleFont = CatalogFont.figtree,
    );
    await tester.pumpAndSettle();
    expect(gap(), greaterThan(before));
    expect(find.text('Lora, Figtree, Public Sans'), findsOneWidget);
    final title = tester.widget<Text>(find.text('Typography'));
    expect(title.style!.fontFamily, startsWith('Figtree'));
    final code = themeFile(settings);
    expect(code, contains('titleFont: GoogleFonts.lora'));
    expect(code, contains('subtitleFont: GoogleFonts.figtree'));
  });

  testWidgets('o destaque de cada grupo vai de borda a borda', (tester) async {
    await pumpPanel(tester, const CreateControls());
    for (final title in ['Presets', 'Shape', 'Tokens']) {
      final tile = find.ancestor(
        of: find.text(title),
        matching: find.byType(ListTile),
      );
      expect(tester.getRect(tile).left, 0);
      expect(tester.getRect(tile).right, 340);
    }
  });

  testWidgets('os grupos seguem do geral para o detalhe', (tester) async {
    final settings = await pumpPanel(tester, const CreateControls());
    final tops = [
      for (final title in [
        'Presets',
        'Colors',
        'Typography',
        'Spacing and size',
        'Shape',
        'Contrast',
        'Tokens',
      ])
        tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('Custom'), findsNothing);
    settings.update(() => settings.brand = const Color(0xFF123456));
    await tester.pumpAndSettle();
    expect(find.text('Custom'), findsOneWidget);
  });

  testWidgets('trocar a principal vale mesmo com o token editado', (
    tester,
  ) async {
    final settings = await pumpPanel(tester, const CreateControls());
    settings.update(() => settings.light[$primary] = const Color(0xFF111111));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Primary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Hex'), '#0F766E');
    await tester.pumpAndSettle();
    expect(
      settings.theme.colors(Brightness.light)[$primary],
      const Color(0xFF0F766E),
    );
  });

  testWidgets('o seletor muda a cor pela área, pelo tom e por OKLCH', (
    tester,
  ) async {
    final settings = await pumpPanel(tester, const CreateControls());
    await tester.tap(find.text('Primary'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'OKLCH'),
      'oklch(0.6 0.15 150)',
    );
    await tester.pumpAndSettle();
    final green = settings.brand!;
    expect(green.g, greaterThan(green.r));
    await tester.drag(find.byType(Slider).at(1), const Offset(-60, 0));
    await tester.pumpAndSettle();
    expect(
      settings.brand!.computeLuminance(),
      lessThan(green.computeLuminance()),
    );
    expect(settings.recent, isNotEmpty);
    await tester.enterText(find.widgetWithText(TextField, 'Hex'), 'azul');
    await tester.pumpAndSettle();
    expect(find.text('Use #0F766E'), findsOneWidget);
  });

  testWidgets('o teclado chega à área de cor e muda a cor', (tester) async {
    final settings = await pumpPanel(tester, const CreateControls());
    await tester.tap(find.text('Primary'));
    await tester.pumpAndSettle();
    final before = HSVColor.fromColor(defaultBrand);
    for (var tabs = 0; tabs < 40 && settings.brand == null; tabs++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final label = FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<Semantics>()
          ?.properties
          .label;
      if (label == 'Saturation and brightness') {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
    }
    await tester.pumpAndSettle();
    expect(HSVColor.fromColor(settings.brand!).value, lessThan(before.value));
  });

  for (final brightness in Brightness.values) {
    for (final contrast in AmilContrast.values) {
      testWidgets(
        'acessibilidade, tema ${brightness.name}, contraste ${contrast.name}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final settings = await pumpPanel(tester, const CreateControls());
          settings.update(
            () => settings
              ..brightness = brightness
              ..contrast = contrast
              ..touch = true,
          );
          await tester.pumpAndSettle();
          Future<void> check(String where) async {
            for (final guideline in [
              androidTapTargetGuideline,
              labeledTapTargetGuideline,
              textContrastGuideline,
            ]) {
              await expectLater(
                tester,
                meetsGuideline(guideline),
                reason: where,
              );
            }
          }

          await check('cores');
          await tester.tap(find.text('Primary'));
          await tester.pumpAndSettle();
          await check('seletor de cor');
          await tester.tap(find.text('Colors'));
          await tester.pumpAndSettle();
          for (final section in [
            'Typography',
            'Spacing and size',
            'Shape',
            'Background',
            'Contrast',
            'Tokens',
          ]) {
            await tester.tap(find.text(section));
            await tester.pumpAndSettle();
            await check(section);
          }
          semantics.dispose();
        },
      );
    }
  }

  testWidgets('a tela do criador passa nas regras de toque e rótulo', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CatalogApp());
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('o tema em edição volta ao abrir de novo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = await loadSettings();
    settings
      ..update(
        () => settings
          ..brightness = Brightness.dark
          ..touch = true
          ..brand = const Color(0xFF7C3AED)
          ..secondary = const Color(0xFFA7F3D0)
          ..palette = AmilPalette.vibrant
          ..vibe = AmilVibe.earthy
          ..density = AmilDensity.spacious
          ..base = AmilBase.stone
          ..contrast = AmilContrast.high
          ..radius = 12
          ..spacing = 4.5
          ..elevation = 0.5
          ..surface = AmilSurface.glass
          ..font = CatalogFont.inter
          ..titleFont = CatalogFont.lora
          ..subtitleFont = CatalogFont.figtree
          ..light[$background] = const Color(0xFF123456)
          ..dark[$card] = const Color(0xFF654321),
      )
      ..remember(const Color(0xFF0F766E));
    await tester.pump(const Duration(seconds: 1));
    final restored = await loadSettings();
    expect(encodeSettings(restored), encodeSettings(settings));
    expect(themeFile(restored), themeFile(settings));

    settings.reset();
    await tester.pump(const Duration(seconds: 1));
    expect(themeFile(await loadSettings()), themeFile(CatalogSettings()));
  });

  test('toda paleta pronta tem contraste, no normal e no alto', () {
    for (final preset in amilPresets) {
      for (final contrast in AmilContrast.values) {
        final settings = CatalogSettings()
          ..contrast = contrast
          ..apply(preset);
        expect(settings.matches(preset), isTrue);
        for (final brightness in Brightness.values) {
          final colors = settings.theme.colors(brightness);
          final reason = '${preset.name}, $contrast, $brightness';
          expect(contrastIssues(colors), isEmpty, reason: reason);
          if (contrast == AmilContrast.standard) continue;
          expect(
            contrastRatio(
              colors[$mutedForeground]! as Color,
              colors[$card]! as Color,
            ),
            greaterThanOrEqualTo(7),
            reason: reason,
          );
        }
        final restored = CatalogSettings();
        decodeSettings(restored, encodeSettings(settings));
        expect(themeFile(restored), themeFile(settings), reason: preset.name);
      }
    }
  });

  testWidgets('a galeria aplica o tema e abre o criador', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = CatalogSettings();
    await tester.pumpWidget(
      CatalogApp(initialLocation: '/gallery', settings: settings),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AmilThemeThumbnail), findsNWidgets(amilPresets.length));
    final kilim = amilPresets.firstWhere((preset) => preset.name == 'Kilim');
    await tester.ensureVisible(find.text('Kilim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kilim'));
    await tester.pumpAndSettle();
    expect(settings.matches(kilim), isTrue);
    expect(find.byType(CreateControls), findsOneWidget);
  });

  testWidgets('todo tema pronto cabe nos blocos e na demo', (tester) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final preset in amilPresets) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          CatalogApp(
            key: ValueKey((preset, brightness)),
            settings: CatalogSettings()
              ..brightness = brightness
              ..apply(preset),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: preset.name);
        await tester.tap(find.byTooltip('Mobile'));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: preset.name);
        expect(find.byType(DemoApp), findsOneWidget);
      }
    }
  });

  testWidgets('vibe e densidade mudam o tema e o arquivo', (tester) async {
    final settings = await pumpPanel(tester, const CreateControls());
    await tester.tap(find.text('Drenched'));
    await tester.pumpAndSettle();
    expect(settings.vibe, AmilVibe.drenched);
    expect(find.text('Grays'), findsNothing);
    await tester.tap(find.text('Spacing and size'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compact'));
    await tester.pumpAndSettle();
    final code = themeFile(settings);
    expect(code, contains('density: AmilDensity.compact'));
    expect(code, contains(r'$controlMd: 36'));
  });

  test('dado salvo inválido não impede de abrir', () {
    for (final source in [
      null,
      '',
      '{',
      '[]',
      '{"palette":"x","brand":"azul","light":{"sumiu":1},"recent":[null]}',
    ]) {
      final settings = CatalogSettings();
      decodeSettings(settings, source);
      expect(encodeSettings(settings), encodeSettings(CatalogSettings()));
    }
    final settings = CatalogSettings();
    decodeSettings(settings, '{"spacing":99,"elevation":-1}');
    expect((settings.spacing, settings.elevation), (6, 0));
  });

  test('lê cor em hex e OKLCH', () {
    expect(parseColor('#0F766E'), const Color(0xFF0F766E));
    expect(parseColor('fff'), const Color(0xFFFFFFFF));
    expect(parseColor('oklch(100% 0 0)'), const Color(0xFFFFFFFF));
    expect(parseColor('oklch(5 1 1)'), isNull);
    expect(parseColor(''), isNull);
  });

  test('o arquivo traz todo token, com os valores em uso', () {
    final settings = CatalogSettings()
      ..font = CatalogFont.inter
      ..spacing = 4.5
      ..elevation = 0
      ..light[$background] = const Color(0xFF123456);
    final code = themeFile(settings);
    for (final token in colorTokens) {
      expect(dartName(token.name).allMatches(code).length, greaterThan(1));
    }
    expect(code, contains('font: GoogleFonts.inter'));
    expect(code, contains('spacing: 4.5'));
    expect(code, contains(r'$background: const Color(0xFF123456)'));
    expect(code, contains(r'$shadowLg: const <BoxShadow>[]'));
  });
}
