import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:amil_ui/themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('todo tema pronto tem contraste, no normal e no alto', () {
    for (final preset in amilPresets) {
      for (final brightness in Brightness.values) {
        for (final high in [false, true]) {
          final colors = preset.theme.colors(
            brightness,
            systemHighContrast: high,
          );
          expect(
            contrastIssues(colors),
            isEmpty,
            reason: '${preset.name}, $brightness, alto contraste: $high',
          );
        }
      }
    }
  });

  testWidgets('o seletor troca o tema do app inteiro e devolve o original', (
    tester,
  ) async {
    addTearDown(() => amilThemePreview.value = null);
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const brand = Color(0xFF0F766E);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => AmilScope(
          theme: const AmilTheme(brand: brand),
          platform: TargetPlatform.iOS,
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAmilThemes(context, themes: amilPresets),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    Color primary() =>
        Theme.of(tester.element(find.text('Open'))).colorScheme.primary;
    expect(primary(), brand);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ink'));
    await tester.pumpAndSettle();
    expect(primary(), const Color(0xFF18181B));
    // Trocar de tema não volta a lista ao topo.
    await tester.drag(find.text('Ink'), const Offset(0, -300));
    await tester.pumpAndSettle();
    double offset() => tester
        .state<ScrollableState>(
          find.ancestor(
            of: find.byType(AmilThemeGallery),
            matching: find.byType(Scrollable),
          ),
        )
        .position
        .pixels;
    final scrolled = offset();
    expect(scrolled, greaterThan(0));
    amilThemePreview.value = amilPresets
        .firstWhere((preset) => preset.name == 'Broadsheet')
        .theme;
    await tester.pumpAndSettle();
    expect(offset(), scrolled);
    await tester.tap(find.text('App theme'));
    await tester.pumpAndSettle();
    expect(primary(), brand);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Try a theme'), findsNothing);
  });

  testWidgets('cada eixo chega aos widgets nativos', (tester) async {
    Future<ThemeData> themeOf(AmilTheme theme, {bool high = false}) async {
      late ThemeData data;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(highContrast: high),
          child: AmilScope(
            theme: theme,
            child: Builder(
              builder: (context) {
                data = Theme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return data;
    }

    final bevel = await themeOf(
      const AmilTheme(
        corner: AmilCorner.bevel,
        borderWidth: 3,
        controlRadius: 999,
        background: AmilBackground(
          AmilPattern.grid,
          light: [Color(0x22000000)],
          dark: [Color(0x22FFFFFF)],
        ),
      ),
    );
    final card = bevel.cardTheme.shape! as BeveledRectangleBorder;
    expect(card.side.width, 3);
    expect(bevel.scaffoldBackgroundColor.a, 0);

    final flat = await themeOf(
      const AmilTheme(
        borderWidth: 0,
        background: AmilBackground(
          AmilPattern.dots,
          light: [Color(0x22000000)],
          dark: [Color(0x22FFFFFF)],
        ),
      ),
      high: true,
    );
    expect((flat.cardTheme.shape! as OutlinedBorder).side.width, 1);
    expect(flat.scaffoldBackgroundColor.a, 1);
  });

  testWidgets('o app soma cores próprias ao tema nativo', (tester) async {
    late ThemeData data;
    await tester.pumpWidget(
      MaterialApp(
        home: AmilScope(
          customize: (theme) => theme.copyWith(
            extensions: [...theme.extensions.values, const _AlarmColors()],
          ),
          child: Builder(
            builder: (context) {
              data = Theme.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(data.extension<_AlarmColors>(), isNotNull);
    expect(data.extension<AmilSurfaceStyle>(), isNotNull);
  });
}

class _AlarmColors extends ThemeExtension<_AlarmColors> {
  const _AlarmColors();

  @override
  _AlarmColors copyWith() => this;

  @override
  _AlarmColors lerp(_AlarmColors? other, double t) => this;
}
